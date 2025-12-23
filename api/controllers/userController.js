import { findUserByEmail, createUser, updateUser, getUserById } from '../services/userService.js';
import { validateFields } from '../utils/validation.js';
import bcrypt from 'bcryptjs';
import { generateToken } from '../middleware/auth.js';
import { createNotification } from '../services/notificationService.js';

// In-memory store for OTPs and pending registration data
const pendingRegistrations = new Map();
const pendingPhoneUpdates = new Map();
const pendingPasswordResets = new Map();

export async function register(req, res) {
  const { email, password, firstName, lastName, phone, address } = req.body;

  if (!email || !password || !phone) {
    return res.status(400).json({ error: 'Missing required fields' });
  }

  const validationErrors = validateFields({ email, password, phone });
  if (validationErrors.length > 0) {
    return res.status(400).json({ error: validationErrors[0] });
  }

  const existing = await findUserByEmail(email);
  if (existing) return res.status(409).json({ error: 'Email exists' });

  // Generate a random 4-digit OTP to match existing UI
  const otp = Math.floor(1000 + Math.random() * 9000).toString();

  // Store pending data
  pendingRegistrations.set(email, {
    data: { email, password, firstName, lastName, phone, address },
    otp: otp,
    expires: Date.now() + 10 * 60000 // 10 minutes
  });

  // IMPORTANT: Log OTP to server CLI as requested
  console.log('------------------------------------');
  console.log(`NEW OTP FOR: ${email}`);
  console.log(`OTP CODE: ${otp}`);
  console.log('------------------------------------');

  res.status(200).json({ message: 'OTP sent successfully' });
}

export async function login(req, res) {
  const { email, password } = req.body;
  const user = await findUserByEmail(email);
  if (!user) return res.status(401).json({ error: 'Invalid credentials' });
  const match = await bcrypt.compare(password, user.password);
  if (!match) return res.status(401).json({ error: 'Invalid credentials' });

  const token = generateToken(user);

  await createNotification(
    user.id,
    "Welcome Back! 👋",
    `Hello ${user.firstName}, glad to see you again!`,
    "offer"
  );

  res.json({ token, userId: user.id });
}

export async function forgotPassword(req, res) {
  const { email } = req.body;
  if (!email) return res.status(400).json({ error: 'Email requested' });

  const user = await findUserByEmail(email);
  if (!user) return res.status(404).json({ error: 'User not found' });

  const otp = Math.floor(1000 + Math.random() * 9000).toString();
  pendingPasswordResets.set(email, {
    otp,
    expires: Date.now() + 10 * 60000
  });

  console.log('------------------------------------');
  console.log(`PASSWORD RESET OTP FOR: ${email}`);
  console.log(`OTP CODE: ${otp}`);
  console.log('------------------------------------');

  res.json({ message: 'OTP sent successfully' });
}

export async function resetPassword(req, res) {
  const { email, otp, newPassword } = req.body;

  const pending = pendingPasswordResets.get(email);
  if (!pending) return res.status(400).json({ error: 'No reset requested for this email' });

  if (pending.expires < Date.now()) {
    pendingPasswordResets.delete(email);
    return res.status(400).json({ error: 'OTP expired' });
  }

  if (pending.otp !== otp) {
    return res.status(400).json({ error: 'Invalid OTP' });
  }

  const user = await findUserByEmail(email);
  const hash = await bcrypt.hash(newPassword, 10);
  await updateUser(user.id, { password: hash });

  pendingPasswordResets.delete(email);
  res.json({ success: true, message: 'Password reset successful' });
}

export async function verifyOtp(req, res) {
  const { email, otp } = req.body;

  const pending = pendingRegistrations.get(email);

  if (!pending) {
    return res.status(400).json({ error: 'No pending registration found for this email' });
  }

  if (pending.expires < Date.now()) {
    pendingRegistrations.delete(email);
    return res.status(400).json({ error: 'OTP expired' });
  }

  if (pending.otp !== otp) {
    return res.status(400).json({ error: 'Invalid OTP' });
  }

  // OTP is correct! Finalize registration
  const { password, ...otherData } = pending.data;
  const hash = await bcrypt.hash(password, 10);

  const user = await createUser({ ...otherData, password: hash });

  await createNotification(
    user.id,
    "Welcome to Tokoto! 🚀",
    "Thanks for joining us. Start exploring our products now!",
    "offer"
  );

  // Clean up
  pendingRegistrations.delete(email);

  res.json({
    success: true,
    message: 'Registration complete',
    userId: user.id,
    email: user.email
  });
}

export async function getProfile(req, res) {
  const userId = req.user.id;
  const user = await getUserById(userId);
  if (!user) return res.status(404).json({ error: 'Not found' });
  res.json(user);
}

export async function updateProfile(req, res) {
  const userId = req.user.id;
  const { currentPassword, ...updateData } = req.body;

  const validationErrors = validateFields(updateData);
  if (validationErrors.length > 0) {
    return res.status(400).json({ error: validationErrors[0] });
  }

  const user = await getUserById(userId);
  if (!user) return res.status(404).json({ error: 'User not found' });

  // 1. Check if ANY data is actually different
  let isDifferent = false;
  for (const key in updateData) {
    if (updateData[key] !== undefined && updateData[key] !== user[key]) {
      // For password, we don't compare directly here, we assume if provided it's new
      if (key === 'password') {
        isDifferent = true;
      } else {
        isDifferent = true;
      }
    }
  }

  if (!isDifferent) {
    return res.status(400).json({ error: 'Data is already up to date. No changes detected.' });
  }

  // 2. Sensitive fields check (email, password)
  if (updateData.email || updateData.password) {
    if (!currentPassword) {
      return res.status(401).json({ error: 'Current password required' });
    }
    const match = await bcrypt.compare(currentPassword, user.password);
    if (!match) {
      return res.status(401).json({ error: 'Incorrect current password' });
    }
  }

  // 3. Phone change OTP logic
  if (updateData.phone && updateData.phone !== user.phone) {
    const otp = Math.floor(1000 + Math.random() * 9000).toString();
    pendingPhoneUpdates.set(userId, {
      newPhone: updateData.phone,
      otp,
      expires: Date.now() + 10 * 60000
    });

    console.log('------------------------------------');
    console.log(`PHONE UPDATE OTP FOR ID: ${userId}`);
    console.log(`NEW PHONE: ${updateData.phone}`);
    console.log(`OTP CODE: ${otp}`);
    console.log('------------------------------------');

    return res.json({
      status: 'OTP_REQUIRED',
      message: 'OTP sent to verify new phone number'
    });
  }

  if (updateData.password) {
    updateData.password = await bcrypt.hash(updateData.password, 10);
  }

  const updatedUser = await updateUser(userId, updateData);
  res.json(updatedUser);
}

export async function verifyPhoneUpdate(req, res) {
  const userId = req.headers.authorization?.split(' ')[1];
  const { otp } = req.body;

  const pending = pendingPhoneUpdates.get(userId);
  if (!pending) {
    return res.status(400).json({ error: 'No pending phone update found' });
  }

  if (pending.expires < Date.now()) {
    pendingPhoneUpdates.delete(userId);
    return res.status(400).json({ error: 'OTP expired' });
  }

  if (pending.otp !== otp) {
    return res.status(400).json({ error: 'Invalid OTP' });
  }

  // OTP Valid! Update phone
  const updatedUser = await updateUser(userId, { phone: pending.newPhone });
  pendingPhoneUpdates.delete(userId);

  res.json(updatedUser);
}

export async function uploadProfilePicture(req, res) {
  if (!req.file) {
    return res.status(400).json({ error: 'No image file provided' });
  }

  const userId = req.user.id;
  const imageUrl = `/uploads/${req.file.filename}`;

  try {
    const updatedUser = await updateUser(userId, { profilePicture: imageUrl });
    res.json(updatedUser);
  } catch (error) {
    res.status(500).json({ error: 'Failed to update user profile picture' });
  }
}

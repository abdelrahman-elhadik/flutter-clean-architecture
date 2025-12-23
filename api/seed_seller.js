import { initDB } from './config/db.js';
import bcrypt from 'bcryptjs';

async function seedUser() {
    const db = await initDB();

    // Check if seller user already exists
    const existing = await db.get('SELECT * FROM users WHERE email = ?', ['seller@shop.com']);

    if (!existing) {
        const hashedPassword = await bcrypt.hash('seller123', 10);
        await db.run(
            'INSERT INTO users (id, email, password, firstName, lastName, phone, address, profilePicture) VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
            [1, 'seller@shop.com', hashedPassword, 'Seller', 'Support', '000000000', 'Shop Office', 'https://i.pravatar.cc/150?u=seller@shop.com']
        );
        console.log('Seller user seeded successfully with ID 1');
    } else {
        await db.run(
            'UPDATE users SET profilePicture = ? WHERE id = 1',
            ['https://i.pravatar.cc/150?u=seller@shop.com']
        );
        console.log('Seller user profile picture updated');
    }
}

seedUser().catch(console.error);

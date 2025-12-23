export const ValidationRules = {
    minPasswordLength: 8,
    emailRegex: /^[a-zA-Z0-9.]+@[a-zA-Z0-9]+\.[a-zA-Z]+/,
    phoneRegex: /^\d{10,15}$/,
};

export function validateEmail(email) {
    return ValidationRules.emailRegex.test(email);
}

export function validatePassword(password) {
    return password && password.length >= ValidationRules.minPasswordLength;
}

export function validatePhone(phone) {
    return ValidationRules.phoneRegex.test(phone);
}

export function validateFields(fields) {
    const errors = [];
    if (fields.email !== undefined && !validateEmail(fields.email)) {
        errors.push('Invalid email format');
    }
    if (fields.password !== undefined && !validatePassword(fields.password)) {
        errors.push(`Password must be at least ${ValidationRules.minPasswordLength} characters long`);
    }
    if (fields.phone !== undefined && !validatePhone(fields.phone)) {
        errors.push('Invalid phone number format');
    }
    return errors;
}

export default class User {
    constructor({ id, email, password, firstName, lastName, phone, address, profilePicture }) {
        this.id = id;
        this.email = email;
        this.password = password;
        this.firstName = firstName;
        this.lastName = lastName;
        this.phone = phone;
        this.address = address;
        this.profilePicture = profilePicture;
    }
}

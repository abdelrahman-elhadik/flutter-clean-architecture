export default class Notification {
    constructor(data) {
        this.id = data.id;
        this.userId = data.userId;
        this.title = data.title;
        this.message = data.message;
        this.type = data.type;
        this.isRead = data.isRead === 1 || data.isRead === true;
        this.createdAt = data.createdAt;
    }
}

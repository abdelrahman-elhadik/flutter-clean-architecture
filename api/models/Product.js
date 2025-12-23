export default class Product {
  constructor({ id, title, description, images, colors, price, rating, isFavourite, isPopular, category }) {
    this.id = id;
    this.title = title;
    this.description = description;
    this.images = typeof images === 'string' ? JSON.parse(images) : images;
    this.colors = typeof colors === 'string' ? JSON.parse(colors) : colors;
    this.price = price;
    this.rating = rating;
    this.isFavourite = isFavourite === 1 || isFavourite === true;
    this.isPopular = isPopular === 1 || isPopular === true;
    this.category = category;
  }
}

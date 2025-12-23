import { initDB } from './config/db.js';

const products = [
    {
        title: "Wireless Controller for PS4™",
        description: "Wireless Controller for PS4™ gives you what you want in your gaming from over precision control your games to sharing …",
        images: JSON.stringify([
            "assets/images/ps4_console_white_1.png",
            "assets/images/ps4_console_white_2.png",
            "assets/images/ps4_console_white_3.png",
            "assets/images/ps4_console_white_4.png",
        ]),
        colors: JSON.stringify(["#F6625E", "#836DB8", "#DECB9C", "#FFFFFF"]),
        price: 64.99,
        rating: 4.8,
        isFavourite: 1,
        isPopular: 1,
        category: "Game"
    },
    {
        title: "Nike Sport White - Man Pant",
        description: "Comfortable and stylish Nike sport pants for men.",
        images: JSON.stringify(["assets/images/Image Popular Product 2.png"]),
        colors: JSON.stringify(["#F6625E", "#836DB8", "#DECB9C", "#FFFFFF"]),
        price: 50.5,
        rating: 4.1,
        isFavourite: 0,
        isPopular: 1,
        category: "Flash Deal"
    },
    {
        title: "Gloves XC Omega - Polygon",
        description: "Professional cycling gloves for better grip and protection.",
        images: JSON.stringify(["assets/images/glap.png"]),
        colors: JSON.stringify(["#F6625E", "#836DB8", "#DECB9C", "#FFFFFF"]),
        price: 36.55,
        rating: 4.1,
        isFavourite: 1,
        isPopular: 1,
        category: "Flash Deal"
    },
    {
        title: "Logitech Headset",
        description: "High-quality gaming headset from Logitech.",
        images: JSON.stringify(["assets/images/wireless headset.png"]),
        colors: JSON.stringify(["#F6625E", "#836DB8", "#DECB9C", "#FFFFFF"]),
        price: 20.20,
        rating: 4.1,
        isFavourite: 1,
        isPopular: 0,
        category: "Daily Gift"
    },
    {
        title: "Smart Watch Series 7",
        description: "The most advanced Apple Watch yet.",
        images: JSON.stringify(["assets/images/Image Popular Product 3.png"]),
        colors: JSON.stringify(["#F6625E", "#836DB8"]),
        price: 399.99,
        rating: 4.9,
        isFavourite: 0,
        isPopular: 1,
        category: "More"
    }
];

async function seed() {
    const db = await initDB();

    // Clear existing products
    await db.run('DELETE FROM products');

    const stmt = await db.prepare(`
    INSERT INTO products (title, description, images, colors, price, rating, isFavourite, isPopular, category)
    VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
  `);

    for (const product of products) {
        await stmt.run(
            product.title,
            product.description,
            product.images,
            product.colors,
            product.price,
            product.rating,
            product.isFavourite,
            product.isPopular,
            product.category
        );
    }

    await stmt.finalize();
    console.log('Seeded products successfully!');
}

seed().catch(err => {
    console.error('Error seeding products:', err);
});

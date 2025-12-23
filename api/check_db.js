import { initDB } from './config/db.js';

async function checkProducts() {
    const db = await initDB();
    const products = await db.all('SELECT * FROM products');
    console.log(JSON.stringify(products, null, 2));
}

checkProducts();

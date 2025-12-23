import { initDB } from './config/db.js';

async function checkPopular() {
    const db = await initDB();
    const products = await db.all('SELECT id, title, isPopular, category FROM products');
    console.log(JSON.stringify(products, null, 2));
}

checkPopular();

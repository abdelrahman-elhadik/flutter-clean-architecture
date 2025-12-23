import { initDB } from './config/db.js';

async function checkSchema() {
    const db = await initDB();
    const schema = await db.all("PRAGMA table_info(products)");
    console.log(JSON.stringify(schema, null, 2));
}

checkSchema();

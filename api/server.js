import app from './app.js';
import { initDB } from './config/db.js';
import fs from 'fs';

const PORT = process.env.PORT || 3000;

async function startServer() {
  // Ensure DB file and tables exist
  if (!fs.existsSync('./database/shopapp.sqlite')) {
    fs.writeFileSync('./database/shopapp.sqlite', '');
  }
  const db = await initDB();
  await db.exec(fs.readFileSync('./database/init.sql', 'utf8'));

  app.locals.db = db;
  app.listen(PORT, () => {
    console.log(`API server running on port ${PORT}`);
  });
}

process.on('uncaughtException', (err) => {
  console.error('FATAL: Uncaught Exception:', err);
});

process.on('unhandledRejection', (reason, promise) => {
  console.error('FATAL: Unhandled Rejection at:', promise, 'reason:', reason);
});

startServer();

import sqlite3 from 'sqlite3';
import { open } from 'sqlite';

let dbInstance = null;

export async function initDB() {
  if (dbInstance) return dbInstance;

  dbInstance = await open({
    filename: './database/shopapp.sqlite',
    driver: sqlite3.Database
  });

  // Enable WAL mode for better concurrency (Write-Ahead Logging)
  // This allows multiple readers and one writer to coexist without locking
  await dbInstance.exec('PRAGMA journal_mode = WAL');

  // Set a busy timeout so if the database is busy, it waits instead of failing immediately
  await dbInstance.exec('PRAGMA busy_timeout = 5000');

  return dbInstance;
}

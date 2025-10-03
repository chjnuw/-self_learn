import mysql from 'mysql2/promise';

export const pool = mysql.createPool({
  host: 'localhost',       // หรือ IP ของ server MySQL
  user: 'root',            // ชื่อผู้ใช้ MySQL
  password: '',
  database: 'db_selflearn',
  waitForConnections: true,
  connectionLimit: 10,
  queueLimit: 0
});
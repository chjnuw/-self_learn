import { pool } from '../utils/db';

export default defineEventHandler(async (event) => {


  // query ข้อมูล
  try {
  const [rows] = await pool.query(`SELECT * FROM employ WHERE role != 'admin'`);
  return rows;
  } catch (error) {
    throw createError({ statusCode: 500, statusMessage: "Server Error" });
  }
});

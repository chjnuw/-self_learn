import { pool } from "../utils/db";

export default defineEventHandler(async (event) => {
  const user = event.context.user as { id: number };
  try {
    const [rows] = await pool.query(`SELECT COUNT(*) as count FROM employ WHERE role != 'admin'`, [user.id]);
    return { count: (rows as any)[0].count };
  } catch (error) {
    console.error("GET /api/employ-count error:", error);
    throw createError({ statusCode: 500, statusMessage: "Server Error" });
  }
});

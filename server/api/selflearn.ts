import { pool } from "../utils/db";
import dayjs from "dayjs";
import utc from "dayjs/plugin/utc";
import timezone from "dayjs/plugin/timezone";

dayjs.extend(utc);
dayjs.extend(timezone);

export default defineEventHandler(async (event) => {
  const user = event.context.user as { id: number; role: string };
  if (!user) {
    throw createError({ statusCode: 401, statusMessage: "Unauthorized" });
  }

  try {
    let rows;
      [rows] = await pool.query(
        `
        SELECT s.*, 
               u.Em_Name AS createdBy, 
               t.title AS title,
               t.fcCompetency,
               t.courseCode
        FROM self_learning s
        LEFT JOIN learning_topics t ON s.topic_id = t.id
        LEFT JOIN employ u ON s.user_id = u.id
        WHERE s.user_id = ?
      `,
        [user.id]
      );
    
    const result = (rows as any[]).map((row) => ({
      ...row,
      startDate: row.startDate
        ? dayjs(row.startDate).tz("Asia/Bangkok").format("YYYY-MM-DD")
        : null,
      endDate: row.endDate
        ? dayjs(row.endDate).tz("Asia/Bangkok").format("YYYY-MM-DD")
        : null,
    }));

    return result;
  } catch (error) {
    console.error("GET /api/selflearn error:", error);
    throw createError({ statusCode: 500, statusMessage: "Server Error" });
  }
});

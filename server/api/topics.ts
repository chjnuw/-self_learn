import { pool } from '../utils/db'
export default defineEventHandler(async () => {
  const [rows] = await pool.query('SELECT id, title, textDetail, default_hours, fcCompetency, courseCode FROM learning_topics') // เปลี่ยน 'topics' เป็นชื่อตารางหัวข้อจริง
  return rows
})
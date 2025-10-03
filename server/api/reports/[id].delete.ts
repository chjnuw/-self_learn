import { pool } from '../../utils/db'
export default defineEventHandler(async (event) => {
  const id = getRouterParam(event, 'id')
  await pool.query(`DELETE FROM self_learning WHERE id=?`, [id])
  return { success: true }
})
import { parse } from 'cookie';
import { pool } from './db';

export async function getUserFromSession(event: any) {
  const cookieHeader = event.node.req.headers.cookie || '';
  const cookies = parse(cookieHeader);
  const sessionToken = cookies['session_token'];
  if (!sessionToken) return null;

  // ดึง user จาก DB โดย session_token
  const [rows]: any = await pool.query(
    'SELECT id, username, Em_Name, role FROM employ WHERE session_token = ?',
    [sessionToken]
  );
  return rows[0] || null;
}

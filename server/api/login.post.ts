// server/api/login.ts
import { pool } from "../utils/db";
// import bcrypt from "bcrypt"; // ถ้าใช้ hashed password
import jwt from "jsonwebtoken";
const SECRET_KEY = process.env.JWT_SECRET || "default_secret";

export default defineEventHandler(async (event) => {
  try {
    const body = await readBody(event);
    const { username, password } = body;

    if (!username || !password) {
      throw createError({ statusCode: 400, statusMessage: "กรุณากรอก Username และ Password" });
    }

    // ดึง user จาก database
    const [rows] = await pool.query(
      'SELECT * FROM employ WHERE username = ?',
      [username]
    ) as any[];

    

    const user = rows[0];
    if (!user) {
      throw createError({ statusCode: 401, statusMessage: "ไม่พบผู้ใช้" });
    }

    // ตรวจสอบรหัสผ่าน (ถ้าเก็บ hashed)
    // const valid = await bcrypt.compare(password, user.password);
    // if (!valid) {
    //   throw createError({ statusCode: 402, statusMessage: "รหัสผ่านไม่ถูกต้อง" });
    // }

        const valid = password === user.password;
    if (!valid) {
      throw createError({ statusCode: 402, statusMessage: "รหัสผ่านไม่ถูกต้อง" });
    }

    // สร้าง JWT token
    const token = jwt.sign(
      { id: user.id, username: user.username, role: user.role },
      process.env.JWT_SECRET || "default_secret",
      { expiresIn: "1h" }
    );

    return { token,
    user: {
      id: user.id,
      username: user.username,
      Em_Name: user.Em_Name,
      role: user.role,
      Em_imges: user.Em_imges,
    }
   };
  } catch (err: any) {
    console.error(err);
    throw createError({ statusCode: err.statusCode || 500, statusMessage: err.statusMessage || "Server Error" });
  }

  
});

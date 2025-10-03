import formidable from "formidable";
import path from "path";
import { pool } from "../utils/db";
import dayjs from "dayjs";

export default defineEventHandler(async (event) => {
  if (event.node.req.method !== "POST") return;

  const form = formidable({
    multiples: true,
    uploadDir: path.join(process.cwd(), "public/uploads"),
    keepExtensions: true,
    maxFileSize: 50 * 1024 * 1024, // 50MB
  });

  return await new Promise((resolve, reject) => {
    form.parse(event.node.req, async (err, fields, files) => {
      if (err) {
        console.error("❌ Upload error:", err);
        return reject(createError({ statusCode: 500, statusMessage: "Upload error" }));
      }

      try {
        // ---------------------------
        // 1. จัดการไฟล์ใหม่
        // ---------------------------
        const uploadedFiles: string[] = [];
        if (files.images) {
          const fileArray = Array.isArray(files.images) ? files.images : [files.images];
          fileArray.forEach((file: any) => {
            if (file?.newFilename) uploadedFiles.push(`/uploads/${file.newFilename}`);
          });
        }

        // ---------------------------
        // 2. เตรียม payload
        // ---------------------------
        const payload = {
          user_id: fields.user_id ? Number(Array.isArray(fields.user_id) ? fields.user_id[0] : fields.user_id) : 1,
          topic_id: fields.topic_id ? Number(Array.isArray(fields.topic_id) ? fields.topic_id[0] : fields.topic_id) : null,
          textDetail: fields.textDetail ? (Array.isArray(fields.textDetail) ? fields.textDetail[0] : fields.textDetail) : "",
          hours: fields.hours ? Number(Array.isArray(fields.hours) ? fields.hours[0] : fields.hours) : 0,
          startDate: fields.startDate ? dayjs(Array.isArray(fields.startDate) ? fields.startDate[0] : fields.startDate).format("YYYY-MM-DD") : null,
          endDate: fields.endDate ? dayjs(Array.isArray(fields.endDate) ? fields.endDate[0] : fields.endDate).format("YYYY-MM-DD") : null,
          status: fields.status ? (Array.isArray(fields.status) ? fields.status[0] : fields.status) : "รออนุมัติ",
          images: uploadedFiles.length ? JSON.stringify(uploadedFiles) : null,
        };

        console.log("🟢 POST payload:", payload);

        // ---------------------------
        // 3. INSERT DB
        // ---------------------------
        const [result]: any = await pool.query(
          `INSERT INTO self_learning 
           (user_id, topic_id, textDetail, hours, startDate, endDate, status, images) 
           VALUES (?, ?, ?, ?, ?, ?, ?, ?)`,
          [
            payload.user_id,
            payload.topic_id,
            payload.textDetail,
            payload.hours,
            payload.startDate,
            payload.endDate,
            payload.status,
            payload.images,
          ]
        );

        resolve({ success: true, id: result.insertId, ...payload });
      } catch (dbErr) {
        console.error("❌ DB insert error:", dbErr);
        reject(createError({ statusCode: 500, statusMessage: "DB insert error" }));
      }
    });
  });
});

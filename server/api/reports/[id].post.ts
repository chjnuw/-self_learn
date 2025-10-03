import formidable from "formidable";
import path from "path";
import { pool } from "../../utils/db";
import dayjs from "dayjs";
import fs from "fs";
import type { IncomingMessage } from "node:http";

// สร้างโฟลเดอร์ upload
const uploadDir = path.join(process.cwd(), "public/uploads");
fs.mkdirSync(uploadDir, { recursive: true });

// ฟังก์ชันช่วย parse form
function parseForm(req: IncomingMessage) {
  const form = formidable({
    multiples: true,
    keepExtensions: true,
    uploadDir,
    maxFileSize: 50 * 1024 * 1024,
    filter: (part) =>
      ["image/png", "image/jpeg", "application/pdf"].includes(
        part.mimetype ?? ""
      ),
  });

  return new Promise<{ fields: any; files: any }>((resolve, reject) => {
    form.parse(req, (err, fields, files) => {
      if (err) reject(err);
      else resolve({ fields, files });
    });
  });
}

// ================= POST API handler =================
export default defineEventHandler(async (event) => {
  if (event.node.req.method !== "POST") {
    throw createError({ statusCode: 405, statusMessage: "Method not allowed" });
  }

  const id = Number(event.context.params?.id);
  console.log("POST self_learning for id:", id);
  if (!id) {
    throw createError({ statusCode: 400, statusMessage: "Missing ID" });
  }

  try {
    // ✅ ดึง user จาก context (ต้องมี middleware auth)
    const user = event.context.user;
    console.log("POST self_learning for user:", user);
    if (!user) {
      throw createError({ statusCode: 401, statusMessage: "Unauthorized" });
    }

    // parse form-data
    const { fields, files } = await parseForm(event.node.req);

    // --- จัดการไฟล์ใหม่ ---
    const uploadedFiles: string[] = [];
    if (files.images) {
      const fileArray = Array.isArray(files.images)
        ? files.images
        : [files.images];
      fileArray.forEach((file: any) => {
        if (file?.newFilename)
          uploadedFiles.push(`/uploads/${file.newFilename}`);
      });
    }

    // --- ดึงไฟล์เดิมจากฟอร์ม ---
    let existingImages: string[] = [];
    if (fields["existingImages[]"]) {
      existingImages = Array.isArray(fields["existingImages[]"])
        ? fields["existingImages[]"]
        : [fields["existingImages[]"]];
    }

    const imagesToSave = [...existingImages, ...uploadedFiles];

    // --- payload ---
    const payload = {
      topic_id: fields.topic_id
        ? Number(
            Array.isArray(fields.topic_id)
              ? fields.topic_id[0]
              : fields.topic_id
          )
        : null,
      textDetail: fields.textDetail
        ? Array.isArray(fields.textDetail)
          ? fields.textDetail[0]
          : fields.textDetail
        : "",
      hours: fields.hours
        ? Number(Array.isArray(fields.hours) ? fields.hours[0] : fields.hours)
        : 0,
      startDate: fields.startDate
        ? dayjs(
            Array.isArray(fields.startDate)
              ? fields.startDate[0]
              : fields.startDate
          ).format("YYYY-MM-DD")
        : null,
      endDate: fields.endDate
        ? dayjs(
            Array.isArray(fields.endDate) ? fields.endDate[0] : fields.endDate
          ).format("YYYY-MM-DD")
        : null,
      status: fields.status
        ? Array.isArray(fields.status)
          ? fields.status[0]
          : fields.status
        : "รออนุมัติ",
      comment: fields.comment
        ? Array.isArray(fields.comment)
          ? fields.comment[0]
          : fields.comment
        : "",
      images: imagesToSave.length ? JSON.stringify(imagesToSave) : null,
      version_count: 0,
      user_id: Number(user.id),
    };

    // --- update DB ---
    await pool.query(
      `UPDATE self_learning SET topic_id=?, textDetail=?, hours=?, startDate=?, endDate=?, status=?, comment=?, images=?,version_count=?, user_id=? WHERE id=?`,
      [
        payload.topic_id,
        payload.textDetail,
        payload.hours,
        payload.startDate,
        payload.endDate,
        payload.status,
        payload.comment,
        payload.images,
        payload.version_count,
        payload.user_id,
        id,
      ]
    );

    // --- ดึงข้อมูลล่าสุดคืน ---
    const [rows]: any = await pool.query(
      `SELECT * FROM self_learning WHERE id=?`,
      [id]
    );

    return { success: true, ...rows[0] };
  } catch (err) {
    console.error("PUT self_learning error:", err);
    throw createError({ statusCode: 500, statusMessage: "Upload or DB error" });
  }
});

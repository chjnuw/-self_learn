import { defineEventHandler, readBody, createError } from "h3";
import { pool } from "~/server/utils/db";

export default defineEventHandler(async (event) => {
  try {
    const { id } = event.context.params as { id: string };
    if (!id) {
      console.warn("Missing report ID");
      return { success: false, message: "Missing report ID" };
    }

    const body = (await readBody(event)) as { status?: string; comment?: string };
    console.log("Request body:", body);

    const idNumber = Number(id);
    if (isNaN(idNumber)) {
      console.warn("Invalid report ID:", id);
      return { success: false, message: "Invalid report ID" };
    }

    // เช็คข้อมูลเดิม
    const [rows] = await pool.query(
      "SELECT * FROM self_learning WHERE id = ?",
      [idNumber]
    );
    console.log("Rows:", rows);
    const existing = (rows as any[])[0];
    console.log("Existing report:", existing);
    if (!existing) {
      throw createError({ statusCode: 404, statusMessage: "Report not found" });
    }

    const newStatus =
      body.status === "อนุมัติ" || body.status === "ไม่อนุมัติ"
        ? body.status
        : existing.status;

        const newComment = body.comment ?? existing.comment;

    // อัปเดต status และ comment
    const [result] = await pool.query(
      "UPDATE self_learning SET status = ?, comment = ? WHERE id = ?",
       [newStatus, newComment, idNumber]
    );
    console.log("Update result:", result);

    // ตรวจสอบ affectedRows
    if ((result as any).affectedRows === 0) {
      console.warn("No rows updated. Maybe data is identical or ID not found.");
    }

    return {
      success: true,
      message: "Report approved successfully",
      updated: {
        ...existing,
        status: newStatus,
        comment: newComment,
      },
    };
  } catch (err) {
    console.error("Error in approve API:", err);
    throw createError({
      statusCode: 500,
      statusMessage: "Internal server error",
    });
  }
});

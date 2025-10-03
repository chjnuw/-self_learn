import jwt from "jsonwebtoken";

export default defineEventHandler((event) => {
const reqUrl = event.node.req.url || "";

// skip non-API requests
if (!reqUrl.startsWith("/api")) return;

const publicPaths = ["/api/login", "/api/register"];
if (publicPaths.some(path => reqUrl.startsWith(path))) return;

// ตรวจ JWT เฉพาะ API ที่ต้อง login
const authHeader = getHeader(event, "authorization");
if (!authHeader) {
    console.log("No auth header:", reqUrl);
    throw createError({ statusCode: 401, statusMessage: "Unauthorized" });
}


  const token = authHeader.split(" ")[1];
  if (!token) {
    console.log("Token missing:", reqUrl);
    throw createError({ statusCode: 401, statusMessage: "Unauthorized" });
  }

  try {
    const decoded = jwt.verify(token, process.env.JWT_SECRET || "default_secret");
    event.context.user = decoded;
    console.log("JWT verified:", decoded);
  } catch (err) {
    console.log("JWT invalid:", err);
    throw createError({ statusCode: 401, statusMessage: "Invalid Token" });
  }
});

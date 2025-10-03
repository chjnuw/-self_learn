import { useUser } from '~/composables/useUser'
import { defineNuxtRouteMiddleware, navigateTo } from '#app'

export default defineNuxtRouteMiddleware((to) => {
  if (!process.client) return; // ทำงานเฉพาะ client

  if (to.path === '/login') return; // หน้า login ไม่ตรวจ

  const user = useUser(); // โหลดจาก localStorage
  let token: string | null = null;

  try {
    token = user.value?.token || (process.client ? localStorage.getItem("token") : null);
  } catch (err) {
    console.warn("localStorage not available:", err);
    token = null;
  }

  if (!token) {
    return navigateTo('/unlogin');
  }

  const allowedRoles = to.meta.allowedRoles as string[] | undefined;

  // ถ้า role ไม่ถูกต้อง หรือ user.value ยัง null
  if (!user.value || (allowedRoles && !allowedRoles.includes(user.value.role))) {
    return navigateTo('/unlogin');
  }
});
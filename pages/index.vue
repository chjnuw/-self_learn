<template>
  <main
    class="px-4 w-full bg-gray-100 flex items-center justify-center min-h-screen"
  >
    <div>
      <div class="py-[4rem]">
        <div class="mb-10 font-serif space-y-4">
          <div class="text-center mb-6 justify-self-center">
            <img
              v-if="user?.Em_imges"
              :src="user.Em_imges"
              alt="รูปโปรไฟล์"
              class="w-32 h-32 rounded-full object-cover mx-auto"
            />
          </div>
          <h1 class="text-center text-gray-600 font-bold text-5xl">
            ยินดีต้อนรับ
          </h1>
          <h1 v-if="user" class="text-center text-gray-600 font-bold text-3xl">
            คุณ <span class="text-blue-600">{{ user.Em_Name }}</span>
          </h1>
        </div>

        <div
          class="flex flex-wrap gap-10  justify-center items-center max-w-4xl mx-auto w-full"
        >
          <div
            class="bg-white p-4 w-68 h-76 rounded-xl shadow-xl transition-transform duration-300 delay-0 hover:delay-100 hover:scale-110 cursor-pointer"
          >
            <NuxtLink to="/self_learn">
              <div>
                <img src="/img/ntpic.png" alt="" class="w-56 mb-4" />
                <h1 class="text-gray-600 text-xl font-bold">
                  บันทึกรายงานการเรียนรู้แบบอิสระ
                </h1>
                <p class="pt-2">Self-Learning</p>
              </div></NuxtLink
            >
          </div>
          <div
            class="bg-white p-4 w-68 h-76 rounded-xl shadow-xl transition-transform duration-300 delay-0 hover:delay-100 hover:scale-110 cursor-pointer"
          >
            <NuxtLink to="/selfdash">
              <div>
                <img src="/img/ntpic.png" alt="" class="w-56 mb-4" />
                <h1 class="text-gray-600 text-xl font-bold">
                  ข้อมูลการเรียนรู้แบบอิสระ
                </h1>
              </div></NuxtLink
            >
          </div>
          <div
            class="bg-white p-4 w-68 h-76 rounded-xl shadow-xl transition-transform duration-300 delay-0 hover:delay-100 hover:scale-110 cursor-pointer"
            v-if="userRole !== 'employee'"
          >
            <NuxtLink to="/commander">
              <div>
                <img src="/img/ntpic.png" alt="" class="w-56 mb-4" />
                <h1 class="text-gray-600 text-xl font-bold">
                  อนุมัติข้อมูลการเรียนรู้
                </h1>
                <p class="pt-2">ส่วนสนับสนุนการเรียนรู้ (MIDOO)</p>
              </div></NuxtLink
            >
          </div>
          <div
            class="bg-white p-4 w-68 h-76 rounded-xl shadow-xl transition-transform duration-300 delay-0 hover:delay-100 hover:scale-110 cursor-pointer"
            v-if="userRole !== 'employee'"
          >
            <NuxtLink to="/employ">
              <div>
                <img src="/img/ntpic.png" alt="" class="w-56 mb-4" />
                <h1 class="text-gray-600 text-xl font-bold">
                  ข้อมูลพนักงาน
                </h1>
              </div></NuxtLink
            >
          </div>
          <div
            class="bg-white p-4 w-68 h-76 rounded-xl shadow-xl transition-transform duration-300 delay-0 hover:delay-100 hover:scale-110 cursor-pointer"
          >
            <div>
              <img src="/img/ntpic.png" alt="" class="w-56 mb-4" />
              <h1 class="text-gray-600 text-xl font-bold">คู่มือการใช้งาน</h1>
            </div>
          </div>
        </div>
      </div>
    </div>
  </main>
</template>

<script setup>
definePageMeta({ layout: "other" });
import { ref, onMounted } from "vue";
const auth = useState("auth");
const token = ref(null);
const user = ref(null);

onMounted(() => {
if (process.client) {
token.value = auth.value?.token || localStorage.getItem("token") || null;
  }
  const storedUser = localStorage.getItem("user");
    if (storedUser) {
      try {
        user.value = JSON.parse(storedUser);
      } catch (e) {
        console.error("parse user error:", e);
      }
    }
});
const userRole = computed(() => {
  return user.value?.role?.toLowerCase() || "employee";  // default เป็น employee
  });
</script>

<style scoped>
/* เขียน CSS เท่านั้น */
</style>

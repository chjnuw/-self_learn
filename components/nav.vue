<template>
  <nav class="bg-[#1e1e2f] text-white shadow-md">
    <div
      class="container mx-auto py-2 px-4 flex items-center justify-between space-x-16"
    >
      <!-- โลโก้ -->
      <div>
        <NuxtLink
          to="/"
          class="flex items-center space-x-2 hover:bg-[#30304a] rounded-lg px-3 py-2"
        >
          <img src="/img/ntpic.png" alt="logo" class="h-10" />
          <span class="text-yellow-50 font-bold text-3xl mt-3">HRD</span>
        </NuxtLink>
      </div>
      <!-- ปุ่มเมนูสำหรับมือถือ -->
      <div class="flex items-center mt-2">
        <div class="flex space-x-4">
          <button class="md:hidden text-3xl" @click="open = !open">
            <i class="fas" :class="open ? 'fa-times' : 'fa-bars'"></i>
          </button>

          <!-- เมนูบนหน้าจอใหญ่ -->
          <div class="hidden md:flex space-x-6 items-center">
            <NuxtLink
              to="/"
              class="hover:text-yellow-500"
              :class="{ 'text-yellow-500 underline': $route.path === '/' }"
              >หน้าแรก</NuxtLink
            >

            <NuxtLink
              to="/self_learn"
              class="hover:text-yellow-500"
              :class="{
                'text-yellow-500 underline': $route.path === '/self_learn',
              }"
              >บันทึกรายงานการเรียนรู้</NuxtLink
            >

            <NuxtLink
              to="/selfdash"
              class="hover:text-yellow-500"
              :class="{
                'text-yellow-500 underline': $route.path === '/selfdash',
              }"
              >ข้อมูลการเรียนรู้</NuxtLink
            >

            <NuxtLink
              v-if="userRole !== 'employee'"
              to="/commander"
              class="hover:text-yellow-500"
              :class="{
                'text-yellow-500 underline': $route.path === '/commander',
              }"
              @click="console.log('clicked commander', $route.path)"
              >อนุมัติข้อมูลการเรียนรู้</NuxtLink
            >
            <NuxtLink
              v-if="userRole !== 'employee'"
              to="/employ"
              class="hover:text-yellow-500"
              :class="{
                'text-yellow-500 underline': $route.path === '/employ',
              }"
              >ข้อมูลพนักงาน</NuxtLink
            >
            <NuxtLink
              to=""
              class="hover:text-yellow-500"
              :class="{
                'text-yellow-500 underline': $route.path === '',
              }"
              >คู่มือการใช้งาน</NuxtLink
            >
          </div>
        </div>
        <!-- ไอคอนโปรไฟล์ -->
        <NuxtLink to="/logout">
          <img
            v-if="user?.Em_imges"
            :src="user.Em_imges"
            alt="รูปโปรไฟล์"
            class="w-12 h-12 rounded-full object-cover mr-4 sm:ml-4"
          />
        </NuxtLink>
      </div>
    </div>
    <!-- เมนูมือถือ -->
    <transition name="navslide">
      <div
        v-if="open"
        class="absolute lg:hidden bg-[#1e1e2f] border-t border-gray-700 flex flex-col px-6 py-4 space-y-4 w-full z-50"
      >
        <NuxtLink
          to="/"
          class="block hover:text-yellow-500"
          :class="{ 'text-yellow-500 underline': $route.path === '/' }"
          @click="open = false"
          >หน้าแรก</NuxtLink
        >

        <NuxtLink
          to="/self_learn"
          class="block hover:text-yellow-500"
          :class="{
            'text-yellow-500 underline': $route.path === '/self_learn',
          }"
          @click="open = false"
          >บันทึกรายงานการเรียนรู้</NuxtLink
        >

        <NuxtLink
          to="/selfdash"
          class="block hover:text-yellow-500"
          :class="{ 'text-yellow-500 underline': $route.path === '/selfdash' }"
          @click="open = false"
          >ข้อมูลการเรียนรู้</NuxtLink
        >

        <NuxtLink
          v-if="userRole !== 'employee'"
          to="/commander"
          class="block hover:text-yellow-500"
          :class="{ 'text-yellow-500 underline': $route.path === '/commander' }"
          @click="open = false"
          >อนุมัติข้อมูลการเรียนรู้</NuxtLink
        >
        <NuxtLink
          v-if="userRole !== 'employee'"
          to="/employ"
          class="block hover:text-yellow-500"
          :class="{ 'text-yellow-500 underline': $route.path === '/employ' }"
          @click="open = false"
          >ข้อมูลพนักงาน</NuxtLink
        >
        <NuxtLink
          to=""
          class="block hover:text-yellow-500"
          :class="{ 'text-yellow-500 underline': $route.path === '' }"
          @click="open = false"
          >คู่มือการใช้งาน</NuxtLink
        >
      </div>
    </transition>
  </nav>
</template>

<script setup>
import { ref, computed, onMounted } from "vue";
const open = ref(false);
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
         console.log("User from localStorage:", user.value);
        console.log("Role after computed:", userRole.value);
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
.navslide-enter-active,
.navslide-leave-active {
  transition: all 0.5s ease;
}
.navslide-enter-from {
  opacity: 0;
  transform: translateY(-10px);
}
.navslide-enter-to {
  opacity: 1;
  transform: translateY(0);
}
.navslide-leave-from {
  opacity: 1;
  transform: translateY(0);
}
.navslide-leave-to {
  opacity: 0;
  transform: translateY(-10px);
}
</style>

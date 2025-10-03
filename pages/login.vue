<template>
  <main class="flex justify-center items-center min-h-screen bg-gray-100">
    <div class="bg-white p-8 rounded-xl shadow-xl w-full max-w-md">
      <h1 class="text-2xl font-bold mb-6 text-center text-blue-900">Login</h1>
      <form @submit.prevent="login">
        <div class="space-y-4">
          <input
            v-model="username"
            type="text"
            placeholder="Username"
            class="w-full border rounded-lg px-4 py-2 focus:ring-2 focus:ring-blue-400 outline-none"
          />
          <input
            v-model="password"
            type="password"
            placeholder="Password"
            class="w-full border rounded-lg px-4 py-2 focus:ring-2 focus:ring-blue-400 outline-none"
          />
          <button
            @click="login"
            class="w-full bg-blue-600 text-white py-2 rounded-lg hover:bg-blue-700 hover:text-black transition cursor-pointer"
          >
            เข้าสู่ระบบ
          </button>
        </div>
      </form>
      <p v-if="errorMessage" class="text-red-500 mt-2 text-center">
        {{ errorMessage }}
      </p>
    </div>
  </main>
</template>

<script setup>
definePageMeta({
  layout: 'default',  // หรือ layout ปกติ
  middleware: []     // ไม่ต้องใส่ authrole
})
import { ref } from "vue";
import { useRouter } from "vue-router";
import { currentUser } from '~/composables/useUser'
import { navigateTo } from '#app';

const username = ref("");
const password = ref("");
const errorMessage = ref("");
const router = useRouter();

const login = async () => {
  try {
    const res = await $fetch("/api/login", {
      method: "POST",
      body: { username: username.value, password: password.value },
    });
currentUser.value = res.user;
    const token = res.token;
    // เก็บ token + user ใน localStorage
    localStorage.setItem("token", res.token);
    localStorage.setItem("user", JSON.stringify(res.user));

    // เก็บใน useState (ใช้ต่อใน Nuxt)
    const auth = useState("auth", () => ({
      token: null,
      user: null,
    }));
    auth.value = {
      token: res.token,
      user: res.user,
    };

     navigateTo('/');
  } catch (err) {
    console.error(err);
    errorMessage.value = err.statusMessage || "เกิดข้อผิดพลาด";
  }
};
</script>

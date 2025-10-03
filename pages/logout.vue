<template>
  <main class="flex justify-center items-center min-h-screen bg-gray-100">
    <div class="bg-white p-8 rounded-xl shadow-xl w-full max-w-md">
      <h1 class="text-2xl font-bold mb-6 text-center text-blue-900">logout</h1>
          <button
            @click="logout"
            class="w-full bg-blue-600 text-white py-2 rounded-lg hover:bg-blue-700 hover:text-black transition cursor-pointer"
          >
            ออกจากระบบ
          </button>
      <p v-if="errorMessage" class="text-red-500 mt-2 text-center">
        {{ errorMessage }}
      </p>
    </div>
  </main>
</template>

<script setup>

function logout() {
  if (process.client) {
    localStorage.removeItem("token");
    localStorage.removeItem("user");
  }
  // ถ้าใช้ useState auth
  const auth = useState("auth");
  auth.value = null;

  // พากลับไปหน้า login
  const router = useRouter();
  router.push("/login");
}
</script>

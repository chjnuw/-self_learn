<template>
  <main class="bg-gray-100 min-h-screen flex items-center justify-center px-4">
    <div class="bg-white p-6 sm:p-10 rounded-2xl shadow-2xl text-center max-w-lg w-full">
      <h1 class="text-3xl sm:text-5xl font-bold text-red-600">ไม่มีสิทธิ์เข้าถึง</h1>
      <p class="mt-4 text-lg sm:text-2xl text-gray-700">กรุณาล็อคอินเข้าสู่ระบบ</p>
      <NuxtLink
        to="/login"
        class="mt-6 inline-block text-lg sm:text-xl font-semibold bg-blue-600 text-white px-6 py-3 rounded-xl shadow hover:text-black hover:bg-blue-700 hover:shadow-lg transition "
        >กลับหน้าล็อคอิน
      </NuxtLink></div>

  </main>
</template>

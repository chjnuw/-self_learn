<template>
  <nav class="bg-[#1e1e2f] text-white shadow-md">
    <div class="container mx-auto py-2 px-4 flex items-center justify-between space-x-16">
      <!-- โลโก้ -->
      <div>
        <NuxtLink
          to="/login"
          class="flex items-center space-x-2 hover:bg-[#30304a] rounded-lg px-3 py-2"
        >
          <img src="/img/ntpic.png" alt="logo" class="h-10" />
          <span class="text-yellow-50 font-bold text-3xl mt-3">HRD</span>
        </NuxtLink>
      </div>
      <!-- ปุ่มเมนูสำหรับมือถือ -->
      <div class="flex items-center mt-2 ">
        <div class="flex space-x-4 hidden">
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
              >บันทึกรายงาน</NuxtLink
            >

            <NuxtLink
              
              to="/commander"
              class="hover:text-yellow-500"
              :class="{
                'text-yellow-500 underline': $route.path === '/commander',
              }"
              >ข้อมูลผู้ให้ข้อมูล</NuxtLink
            >

            <NuxtLink
              to="/selfdash"
              class="hover:text-yellow-500"
              :class="{
                'text-yellow-500 underline': $route.path === '/selfdash',
              }"
              >ข้อมูลรายงาน</NuxtLink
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
          >บันทึกรายงาน</NuxtLink
        >

        <NuxtLink
 
          to="/commander"
          class="block hover:text-yellow-500"
          :class="{ 'text-yellow-500 underline': $route.path === '/commander' }"
          @click="open = false"
          >ข้อมูลผู้ให้ข้อมูล</NuxtLink
        >

        <NuxtLink
          to="/selfdash"
          class="block hover:text-yellow-500"
          :class="{ 'text-yellow-500 underline': $route.path === '/selfdash' }"
          @click="open = false"
          >ข้อมูลรายงาน</NuxtLink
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
import { ref } from "vue";

const open = ref(false);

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

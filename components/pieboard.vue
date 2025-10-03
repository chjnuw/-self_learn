<template>
  <div class="max-w-4xl mx-auto p-6 space-y-10">
    <div class="bg-white p-6 rounded-xl shadow-lg">
      <h2 class="text-xl font-semibold mb-6 text-center text-gray-700">กราฟสัดส่วนผู้เรียน</h2>
      <Pie :data="chartDataObj" :options="chartOptions" />
    </div>
  </div>
</template>
<script setup>
import { ref, onMounted, computed } from "vue";
import { Pie } from "vue-chartjs";
import { Chart as ChartJS, Title, Tooltip, Legend, ArcElement } from "chart.js";

ChartJS.register(Title, Tooltip, Legend, ArcElement);

const employees = ref([]);

// ดึงข้อมูลจาก API
async function fetchItems() {
  try {
    const data = await $fetch("/api/selflearn");
    items.value = Array.isArray(data)
      ? data.sort((a, b) => b.id - a.id)
      : [];
  } catch (err) {
    console.error("Error fetching items:", err);
  }
}

// ====== Computed เพื่อเตรียม chart ======
const countByCourse = computed(() =>
  [1, 2, 3, 4].map(
    (courseId) =>
      employees.value.filter((emp) => emp.courses.includes(courseId)).length
  )
);

const notRegisteredCount = computed(
  () => employees.value.filter((emp) => emp.courses.length === 0).length
);

const chartLabels = [
  "หลักสูตร 1",
  "หลักสูตร 2",
  "หลักสูตร 3",
  "หลักสูตร 4",
  "ยังไม่ลงหลักสูตร",
];

const chartColors = [
  "#f87171", // แดง
  "#60a5fa", // ฟ้า
  "#fbbf24", // เหลือง
  "#34d399", // เขียว
  "#a78bfa", // ม่วง
];

const chartDataObj = computed(() => ({
  labels: chartLabels,
  datasets: [
    {
      label: "จำนวนผู้เรียน",
      data: [...countByCourse.value, notRegisteredCount.value],
      backgroundColor: chartColors,
      borderColor: "#fff",
      borderWidth: 2,
    },
  ],
}));

const chartOptions = {
  responsive: true,
  plugins: {
    legend: {
      position: "top",
      labels: { font: { size: 14 } },
    },
    title: {
      display: true,
      text: "สัดส่วนจำนวนผู้เรียนตามหลักสูตร",
      font: { size: 18 },
    },
  },
};
</script>

<style scoped>
/* ไม่ต้องใส่อะไรเพิ่ม Tailwind ครอบคลุมหมด */
</style>

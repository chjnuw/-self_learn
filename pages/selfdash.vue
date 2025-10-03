<template>
  <main class="bg-gray-100 min-h-screen px-2">
    <div class="flex flex-col xl:flex-row py-10 gap-6 mx-auto justify-center">
      <div class="max-w-6xl p-4">
        <h1
          class="text-2xl sm:text-3xl font-bold mb-6 text-center text-gray-700 py-4"
        >
          รายงานภาพรวมการเรียนรู้แบบอิสระ
        </h1>

        <div class="bg-white p-4 sm:p-6 rounded-xl shadow-xl max-w-4xl mx-auto">
          <h2
            class="text-lg sm:text-3xl font-semibold text-blue-900 text-left sm:text-left mb-4"
          >
            กราฟสรุปข้อมูลการเรียนรู้
          </h2>
          <div class="text-center sm:text-start mt-6 mb-4">
            <button
              @click="downloadPdf"
              class="bg-blue-600 text-white px-4 py-2 rounded hover:bg-blue-700 transition shadow-xl cursor-pointer"
            >
              ดาวน์โหลดกราฟเป็นภาพ
            </button>
          </div>
          <!-- Dropdown เลือกช่วงเวลา -->
          <label class="block mb-2 font-bold">เลือกช่วงเวลา:</label>
          <select
            v-model="selectedRange"
            @change="updateFilteredData"
            class="border rounded px-3 py-1 mb-4"
          >
            <option value="1">1 เดือนล่าสุด</option>
            <option value="3">3 เดือนล่าสุด</option>
            <option value="6">6 เดือนล่าสุด</option>
            <option value="12">1 ปีล่าสุด</option>
          </select>
          <div class="w-full h-full sm:h-full" ref="chartContainer">
            <Bar
              :data="chartData"
              :options="chartOptions"
              class="w-full h-[24rem] sm:h-[28rem]"
            />
          </div>
        </div>
        <div class="bg-white my-10 rounded-xl shadow-xl w-full max-w-7xl">
          <!-- ส่วนหัว -->
          <div class="p-4 sm:p-8">
            <h1 class="text-2xl sm:text-4xl pb-4 text-blue-900 font-semibold">
              feedback
            </h1>
          </div>
          <!-- ส่วนควบคุม -->
          <div class="w-full px-4 sm:px-8 pb-8">
            <div class="flex flex-col lg:flex-row justify-end mb-8">
              <!-- ค้นหา -->
              <div class="relative w-full sm:w-auto">
                <input
                  v-model="searchText"
                  type="text"
                  placeholder="Search..."
                  class="border rounded-lg px-4 py-2 w-full lg:w-72 focus:outline-none focus:ring-2 focus:ring-blue-400 pr-8"
                />
                <button
                  v-if="searchText"
                  @click="clearSearch"
                  class="absolute right-3 top-1/2 -translate-y-1/2 text-gray-500 hover:text-red"
                >
                  <i class="fa-solid fa-x"></i>
                </button>
                <span
                  v-else
                  class="absolute right-3 top-1/2 -translate-y-1/2 text-gray-400 pointer-events-none"
                >
                  <i class="fa-solid fa-magnifying-glass"></i>
                </span>
              </div>
            </div>
            <div class="flex flex-wrap justify-between">
              <h1 class="text-xl font-bold px-6 pb-4">ตารางแสดงข้อมูลรายงาน</h1>
              <div class="px-4 pb-4">
                <input
                  type="checkbox"
                  class="border rounded-lg w-4 h-4 focus:ring-2 focus:ring-blue-400 outline-none mr-4 cursor-pointer"
                  :checked="isAllSelected"
                  @change="toggleSelectAll"
                />
                เลือกรายงานทั้งหมด
              </div>
            </div>

            <!-- ตาราง -->

            <div class="overflow-auto rounded-xl shadow-sm">
              <table class="min-w-full bg-gray-200 rounded-xl overflow-hidden">
                <thead>
                  <tr class="font-semibold text-base">
                    <th class="py-2 px-4 border-b">NO.</th>
                    <th class="py-2 px-4 border-b">รายชื่อเรื่องที่เรียน</th>
                    <th class="py-2 px-4 border-b">วันที่เริ่มเรียน</th>
                    <th class="py-2 px-4 border-b">วันที่สิ้นสุดการเรียน</th>
                    <th class="py-2 px-4 border-b">สถานะ</th>
                    <th class="py-2 px-4 border-b">feedback</th>
                    <th class="py-2 px-4 border-b"></th>
                  </tr>
                </thead>
                <tbody>
                  <tr class="bg-green-100 text-green-900 font-semibold">
                    <td colspan="7" class="px-4 py-2">
                      รายงานที่อนุมัติแล้ว
                      {{ totalApprovedItems }} รายการ
                    </td>
                  </tr>
                  <tr v-if="pagedApprovedItems.length === 0">
                    <td class="py-4 px-4 text-center" :colspan="7">
                      No entries found.
                    </td>
                  </tr>

                  <tr
                    v-for="(item, index) in pagedApprovedItems"
                    :key="item.id"
                    :class="index % 2 === 0 ? 'bg-gray-100' : 'bg-white'"
                    class="hover:bg-blue-100 transition pb-8"
                  >
                    <td class="py-3 px-4 text-center">
                      {{ (currentPage - 1) * itemsPerPage + index + 1 }}
                    </td>
                    <td class="py-3 px-4 text-center">{{ item.title }}</td>
                    <td class="py-3 px-4 text-center">{{ item?.startDate }}</td>
                    <td class="py-3 px-4 text-center">{{ item?.endDate }}</td>
                    <td class="py-3 px-4 text-center">
                      <span :class="getStatusLabel(item.status).color">
                        {{ getStatusLabel(item.status).text }}
                      </span>
                    </td>
                    <td class="py-2 px-4 text-center">
                      <button
                        class="text-white bg-[#F4B400] hover:bg-yellow-600 rounded px-4 py-1 cursor-pointer hover:text-black"
                        @click="openDetailPopup(item)"
                      >
                        ตรวจสอบ
                      </button>
                    </td>
                    <td class="py-2 px-4">
                      <input
                        type="checkbox"
                        class="text-white bg-blue-500 hover:bg-blue-600 rounded px-4 py-1 cursor-pointer hover:text-black w-4 h-4"
                        :value="item.id"
                        v-model="selectedIds"
                      />
                    </td>
                  </tr>
                  <tr class="bg-red-100 text-red-900 font-semibold">
                    <td colspan="7" class="px-4 py-2">
                      รายงานที่ไม่อนุมัติ
                      {{ totaldeniedItems }} รายการ
                    </td>
                  </tr>
                  <tr v-if="pagedDeniedItems.length === 0">
                    <td class="py-4 px-4 text-center" :colspan="7">
                      No entries found.
                    </td>
                  </tr>

                  <tr
                    v-for="(item, index) in pagedDeniedItems"
                    :key="item.id"
                    :class="index % 2 === 0 ? 'bg-gray-100' : 'bg-white'"
                    class="hover:bg-blue-100 transition pb-8"
                  >
                    <td class="py-3 px-4 text-center">
                      {{ (currentPage - 1) * itemsPerPage + index + 1 }}
                    </td>
                    <td class="py-3 px-4 text-center">{{ item.title }}</td>
                    <td class="py-3 px-4 text-center">{{ item?.startDate }}</td>
                    <td class="py-3 px-4 text-center">{{ item?.endDate }}</td>
                    <td class="py-3 px-4 text-center">
                      <span :class="getStatusLabel(item.status).color">
                        {{ getStatusLabel(item.status).text }}
                      </span>
                    </td>
                    <td class="py-2 px-4 text-center">
                      <button
                        class="text-white bg-[#F4B400] hover:bg-yellow-600 rounded px-4 py-1 cursor-pointer hover:text-black"
                        @click="openDetailPopup(item)"
                      >
                        ตรวจสอบ
                      </button>
                    </td>
                    <td class="py-2 px-4"></td>
                  </tr>
                </tbody>
              </table>
            </div>

            <!-- pagination -->
            <div class="flex gap-4 items-center justify-center pt-8">
              <button
                :disabled="currentPage === 1"
                @click="prevPage"
                class="flex bg-gray-300 rounded-full size-8 items-center justify-center cursor-pointer hover:bg-gray-400"
              >
                <i class="fa-solid fa-arrow-left"></i>
              </button>
              <span>หน้า {{ currentPage }} / {{ totalPages }}</span>
              <button
                :disabled="currentPage === totalPages"
                @click="nextPage"
                class="flex bg-gray-300 rounded-full size-8 items-center justify-center cursor-pointer hover:bg-gray-400"
              >
                <i class="fa-solid fa-arrow-right"></i>
              </button>
            </div>
            <div class="justify-self-center p-4 mt-6">
              <button
                @click="downloadZip"
                :disabled="selectedIds.length === 0"
                class="px-4 py-2 rounded-xl text-white transition-all cursor-pointer bg-green-600 hover:bg-green-700 disabled:bg-gray-400 disabled:cursor-not-allowed"
              >
                ดาวน์โหลด ZIP
              </button>
            </div>
          </div>
        </div>
      </div>
      <!-- Popup -->
      <transition name="fade" class="transition-all duration-2000">
        <div
          v-if="showPopup"
          class="fixed inset-0 z-50 bg-black/30 flex justify-center items-center"
          tabindex="0"
          @keydown.esc="showPopup = false"
        >
          <div
            class="relative max-h-[90vh] overflow-auto p-4 w-[90vw] max-w-none mx-auto"
          >
            <div
              class="bg-white rounded-xl text-center w-full px-6 py-6"
              @click.stop
            >
              <div class="bg-blue-100 rounded-t-xl px-6 py-4 shadow-sm">
                <h1 class="text-xl text-start text-blue-900 font-bold">
                  รายการบันทึกข้อมูลการเรียนรู้แบบอิสระ
                </h1>
              </div>
              <div class="pt-6 px-2 sm:px-6">
                <div class="space-y-6 mt-6">
                  <div class="flex flex-col sm:flex-row gap-4">
                    <label class="w-full sm:w-52 text-left">ผู้บันทึก</label>
                    <input
                      v-model="createdBy"
                      type="text"
                      class="border rounded-lg px-4 py-2 w-full focus:ring-2 focus:ring-blue-400 outline-none"
                      readonly
                    />
                  </div>
                  <div class="flex flex-col sm:flex-row gap-4">
                    <label class="w-full sm:w-52 text-left"
                      >หัวข้อรายงานการเรียนรู้แบบอิสระ</label
                    >
                    <input
                      v-model="title"
                      type="text"
                      class="border rounded-lg px-4 py-2 w-full focus:ring-2 focus:ring-blue-400 outline-none"
                      readonly
                    />
                  </div>

                  <div class="flex flex-col sm:flex-row gap-4">
                    <label class="w-full sm:w-52 text-left"
                      >รายละเอียดการเรียนรู้แบบอิสระ</label
                    >
                    <textarea
                      v-model="textDetail"
                      rows="6"
                      class="border rounded-lg px-4 py-2 w-full focus:ring-2 focus:ring-blue-400 outline-none"
                      readonly
                    />
                  </div>

                  <div class="flex flex-col sm:flex-row gap-4 pt-2">
                    <label class="w-full sm:w-52 text-left"
                      >จำนวนชั่วโมงการเรียน</label
                    >
                    <input
                      type="hours"
                      min="1"
                      v-model.number="hours"
                      @input="checkMin"
                      class="w-full rounded-lg px-4 py-2 border border-gray-500 focus:ring-2 focus:ring-blue-300 focus:border-blue-500 outline-none"
                      readonly
                    />
                  </div>

                  <div class="flex flex-col sm:flex-row gap-4 mb-4 items-start">
                    <label class="w-full sm:w-52 text-left pt-2"
                      >เลือกวันที่เริ่มเรียนรู้</label
                    >
                    <div class="w-full relative">
                      <ClientOnly>
                        <flat-pickr
                          id="input-startDate"
                          v-model="startDate"
                          :config="config"
                          :readonly="true"
                          class="w-full pr-10 rounded-lg px-4 py-2 border border-gray-500 focus:ring-2 focus:ring-blue-300 focus:border-blue-500 outline-none"
                        />
                      </ClientOnly>
                    </div>
                  </div>

                  <div class="flex flex-col sm:flex-row gap-4 items-start">
                    <label class="w-full sm:w-52 text-left pt-2"
                      >เลือกวันที่สิ้นสุดการเรียนรู้</label
                    >
                    <div class="w-full relative">
                      <ClientOnly>
                        <flat-pickr
                          id="input-endDate"
                          v-model="endDate"
                          :config="config"
                          :readonly="true"
                          class="w-full pr-10 rounded-lg px-4 py-2 border border-gray-500 focus:ring-2 focus:ring-blue-300 focus:border-blue-500 outline-none"
                        />
                      </ClientOnly>
                    </div>
                  </div>
                  <div class="flex flex-col sm:flex-row gap-4">
                    <label class="w-full sm:w-52 text-left"
                      >FC Competency</label
                    >
                    <input
                      type="text"
                      :value="fcCompetency"
                      class="w-full pr-10 rounded-lg px-4 py-2 border border-gray-500 focus:ring-2 focus:ring-blue-300 focus:border-blue-500 outline-none"
                      readonly
                    />
                  </div>
                  <div class="flex flex-col sm:flex-row gap-4">
                    <label class="w-full sm:w-52 text-left"
                      >รหัสหลักสูตร (ถ้ามี)</label
                    >
                    <input
                      v-model="courseCode"
                      type="text"
                      class="border rounded-lg px-4 py-2 w-full focus:ring-2 focus:ring-blue-400 outline-none"
                      readonly
                    />
                  </div>
                  <div class="flex flex-col sm:flex-row gap-4">
                    <label class="w-full sm:w-52 text-left">เลือกรูปภาพ</label>
                    <div class="w-full p-6">
                      <MultiImageUploader
                        v-model="multiImages"
                        :readonly="true"
                      />
                    </div>
                  </div>

                  <div class="flex flex-col sm:flex-row gap-4">
                    <label class="w-full sm:w-52 text-left"
                      >เพิ่มความคิดเห็นโดยผู้บังคับบัญชา</label
                    >
                    <textarea
                      v-model="comment"
                      rows="6"
                      readonly
                      class="border rounded-lg px-4 py-2 w-full focus:ring-2 focus:ring-blue-400 outline-none"
                    />
                  </div>
                  <!-- ปุ่ม -->
                  <div
                    class="flex flex-col-reverse sm:flex-row justify-center gap-4 pt-10"
                  >
                    <button
                      @click="closePopup"
                      class="px-4 py-2 bg-red-500 text-white rounded-xl hover:bg-red-600 cursor-pointer"
                    >
                      ยกเลิก
                    </button>
                    <button
                      v-if="selectedItem?.status !== 'อนุมัติ'"
                      @click="goToSelfLearn(selectedItem?.id)"
                      class="px-4 py-2 bg-yellow-500 text-white rounded-xl hover:bg-yellow-600 cursor-pointer"
                    >
                      แก้ไขข้อมูล
                    </button>
                  </div>
                </div>
              </div>
            </div>
          </div>
        </div>
      </transition>

      <div
        class="bg-white p-4 xl:p-6 rounded-xl shadow-xl max-w-6xl w-auto xl:w-[23rem] mb-20 xl:my-20 hidden xl:block"
      >
        <h2
          class="text-lg sm:text-3xl font-semibold text-blue-900 text-left sm:text-left mb-4"
        >
          Timeline
        </h2>
        <ReportList api-url="/api/selflearn" />
      </div>
      <details class="block xl:hidden -mt-10 mb-10">
        <summary class="cursor-pointer font-semibold text-blue-900 text-lg">
          ดู Timeline
        </summary>
        <div class="mb-20 bg-white p-4 xl:p-6 rounded-xl shadow-xl max-w-6xl">
          <ReportList api-url="/api/selflearn" />
        </div>
      </details>
    </div>
  </main>
</template>

<script setup>
definePageMeta({ layout: "other" });
import { onMounted, ref, computed, nextTick } from "vue";
import ReportList from "@/components/timeline.vue";
import MultiImageUploader from "@/components/MultiImageUploader.vue";
import flatPickr from "vue-flatpickr-component";
import "flatpickr/dist/flatpickr.css";
import { PDFDocument } from "pdf-lib";
import { useRouter } from "vue-router";
const router = useRouter();
import html2canvas from "html2canvas";
import dayjs from "dayjs";
import { Bar } from "vue-chartjs";
import {
  Chart as ChartJS,
  Title,
  Tooltip,
  Legend,
  BarElement,
  CategoryScale,
  LinearScale,
} from "chart.js";

ChartJS.register(
  Title,
  Tooltip,
  Legend,
  BarElement,
  CategoryScale,
  LinearScale
);

// ================== ตัวแปร ==================
const items = ref([]);
const selectedRange = ref("3"); // ค่าเริ่มต้น: 3 เดือน
const chartData = ref({ labels: [], datasets: [] });
const chartOptions = ref({});

// ================== ฟังก์ชันช่วย ==================
function getLastMonths(n) {
  const now = new Date();
  const months = [];
  for (let i = 0; i < n; i++) {
    const d = new Date(now.getFullYear(), now.getMonth() - i, 1);
    months.push(
      `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, "0")}`
    );
  }
  return months.reverse();
}

function updateFilteredData() {
  const lastMonths = getLastMonths(parseInt(selectedRange.value));
  const filtered = items.value
    .filter((item) => item.status === "อนุมัติ")
    .filter((item) => lastMonths.includes(item.month));
  const labels = filtered.map((item) => item.title);
  const data = filtered.map((item) => item.hours);
  const maxHour = Math.max(...data, 0);

  const colors = [
    "#f87171",
    "#60a5fa",
    "#fbbf24",
    "#34d399",
    "#a78bfa",
    "#f472b6",
    "#38bdf8",
    "#facc15",
    "#4ade80",
    "#c084fc",
  ];

  const isMobile = process.client ? window.innerWidth <= 640 : false;

  chartData.value = {
    labels,
    datasets: [
      {
        label: `ชั่วโมงเรียน (${selectedRange.value} เดือนล่าสุด)`,
        data,
        backgroundColor: labels.map((_, i) => colors[i % colors.length]),
        borderRadius: 10,
      },
    ],
  };

  chartOptions.value = {
    responsive: true,
    maintainAspectRatio: false,
    indexAxis: isMobile ? "x" : "y",
    plugins: {
      legend: { display: false },
      title: {
        display: true,
        text: `แผนภูมิชั่วโมงเรียน (${selectedRange.value} เดือนล่าสุด)`,
        font: { size: 20, weight: "bold" },
      },
    },
    scales: {
      x: {
        beginAtZero: true,
        suggestedMax: maxHour + 1,
        title: {
          display: !isMobile,
          text: "ชั่วโมงเรียน",
          color: "#ef4444",
          font: { size: 18, weight: "bold" },
        },
      },
      y: {
        beginAtZero: true,
        suggestedMax: maxHour + 1,
        title: {
          display: isMobile,
          text: "ชั่วโมงเรียน",
          color: "#ef4444",
          font: { size: 14, weight: "bold" },
        },
      },
    },
  };
}

// ================== โหลดข้อมูลจาก DB ==================
import { useUser } from "~/composables/useUser";
if (process.client) {
  window.addEventListener("resize", () => {
    updateFilteredData(); // อัปเดท chartOptions ใหม่
  });
}
onMounted(async () => {
  let token = null;
  if (process.client) {
    token = localStorage.getItem("token");
  }

  if (!token) {
    router.push("/login");
    return;
  }

  try {
    const data = await $fetch("/api/selflearn", {
      headers: {
        Authorization: `Bearer ${token}`,
      },
    });
    let allData = Array.isArray(data)
      ? data.sort((a, b) => b.id - a.id) // ล่าสุดขึ้นบน
      : [];

    items.value = allData;
    items.value = data.map((item) => ({
      ...item,
      month: item.createdAt.slice(0, 7),
      label: `${item.title} (${item.createdBy})`,
      hours: item.hours || 0,
    }));
    updateFilteredData();
  } catch (err) {
    console.error("Fetch error:", err);
    router.push("/login");
  }
});
// ================== อัปเดทเมื่อเลือกช่วงเวลา ==================
watch(selectedRange, () => {
  updateFilteredData();
});

// ================== ส่วนตัวแปรสถานะ (State) ==================
const numberValue = ref(0);
const quantity = ref(1);
const currentPage = ref(1);
const itemsPerPage = 5;
const isLoading = ref(false);
const loadingMode = ref("save"); // "save" หรือ "delete"
const showPopup = ref(false);
const title = ref("");
const textDetail = ref("");
const today = new Date();
const startDate = ref(null);
const endDate = ref(null);
const comment = ref("");
const courseCode = ref("");
const searchText = ref("");
const showSuccessPopup = ref(false);
const successMessage = ref("บันทึกสำเร็จ!"); // เพิ่มตัวแปรข้อความสำเร็จ
const deleteSuccessPopup = ref(false);
const alert = ref(false);
const selectedItem = ref(null);
const deletingId = ref(null);
const hours = ref(null);
const fcCompetency = ref("");
const multiImages = ref([]);
const showdeletePopup = ref(false);
const createdAt = ref("");

// ...existing code...

// ================== ส่วนตัวแปร error สำหรับแต่ละช่อง ==================
const errors = ref({
  title: false,
  textDetail: false,
  numberValue: false,
  fcCompetency: false,
  startDate: false,
  endDate: false,
});

// ================== ส่วนการแบ่งหน้า (Pagination) ==================
const totalApprovedItems = computed(() => filteredApprovedItems.value.length);
const totaldeniedItems = computed(() => filtereddeniedItems.value.length);
const filteredApprovedItems = computed(() => {
  return items.value
    .filter((item) => item.status === "อนุมัติ") // กรองเฉพาะอนุมัติ
    .filter((item) => {
      if (!searchText.value) return true;
      const text = searchText.value.toLowerCase();
      return (
        item.title?.toLowerCase().includes(text) ||
        item.fcCompetency?.toLowerCase().includes(text)
      );
    });
});

const filtereddeniedItems = computed(() => {
  return items.value
    .filter((item) => item.status === "ไม่อนุมัติ") // กรองเฉพาะไม่อนุมัติ
    .filter((item) => {
      if (!searchText.value) return true;
      const text = searchText.value.toLowerCase();
      return (
        item.title?.toLowerCase().includes(text) ||
        item.fcCompetency?.toLowerCase().includes(text)
      );
    });
});
const pagedApprovedItems = computed(() => {
  const start = (currentPage.value - 1) * itemsPerPage;
  const end = start + itemsPerPage;
  return filteredApprovedItems.value.slice(start, end);
});
const pagedDeniedItems = computed(() => {
  const start = (currentPage.value - 1) * itemsPerPage;
  const end = start + itemsPerPage;
  return filtereddeniedItems.value.slice(start, end);
});
const totalPages = computed(() => {
  const maxApproved = Math.ceil(
    filteredApprovedItems.value.length / itemsPerPage
  );
  const maxDenied = Math.ceil(filtereddeniedItems.value.length / itemsPerPage);
  return Math.max(maxApproved, maxDenied);
});
function prevPage() {
  if (currentPage.value > 1) currentPage.value--;
}
function nextPage() {
  if (currentPage.value < totalPages.value) currentPage.value++;
}
function clearSearch() {
  searchText.value = "";
  currentPage.value = 1;
}
// ================== ส่วนควบคุม Popup & ฟอร์ม ==================
function closePopup() {
  showPopup.value = false;
}

const createdBy = ref("");
function openDetailPopup(item) {
  selectedItem.value = item;
  createdBy.value = item.createdBy || "";
  title.value = item.title || "";
  textDetail.value = item.textDetail || "";
  hours.value = item.hours || null;
  startDate.value = item.startDate ? new Date(item.startDate) : new Date();
  endDate.value = item.endDate ? new Date(item.endDate) : new Date();
  fcCompetency.value = item.fcCompetency || "";
  courseCode.value = item.courseCode || "";
  comment.value = item.comment || "";

  try {
    multiImages.value = item.images ? JSON.parse(item.images) : [];
  } catch {
    multiImages.value = [];
  }

  showPopup.value = true;
  console.log("Popup opened for:", item);
}
// ================== แก้ไขข้อมูล ==================
function goToSelfLearn(id) {
  if (!id) return;
  router.push({ path: "/self_learn", query: { editId: id } });
}
// ================== ส่วนฟังก์ชันช่วยเหลือ (Utils) ==================
const approvedItems = computed(() =>
  items.value.filter((item) => item.status === "อนุมัติ")
);

function getStatusLabel(status) {
  if (status === "รออนุมัติ")
    return { color: "text-orange-500", text: "รออนุมัติ" };
  if (status === "อนุมัติ") return { color: "text-green-500", text: "อนุมัติ" };
  if (status === "ไม่อนุมัติ")
    return { color: "text-red-700", text: "ไม่อนุมัติ" };
  return { color: "text-gray-500", text: "ไม่ทราบสถานะ" };
}
function checkMin() {
  if (numberValue.value < 1) {
    numberValue.value = 1;
  }
}
function onFileChange(e) {
  const file = e.target.files[0];
  if (file) {
    console.log("เลือกรูป:", file.name);
  }
}
const config = {
  dateFormat: "d/m/Y",
  disableMobile: true,
  clickOpens: false,
  locale: "th", // ถ้าอยากใช้ภาษาไทย ให้ติดตั้ง locale เพิ่ม
};

const flatpickrKey = ref(0);

onMounted(() => {
  if (process.client) {
    setTimeout(() => {
      flatpickrKey.value++;
    }, 300); // รอ DOM render
  }
});

const chartContainer = ref(null);
const downloadPdf = async () => {
  if (!chartContainer.value) return;

  // แปลง DOM (canvas หรือ div) เป็นภาพ PNG
  const canvas = await html2canvas(chartContainer.value);
  const imgData = canvas.toDataURL("image/png");

  // สร้าง PDF ใหม่
  const pdfDoc = await PDFDocument.create();

  // เพิ่มหน้าใหม่ ขนาดเท่ากับ canvas
  const page = pdfDoc.addPage([canvas.width, canvas.height]);

  // แปลง DataURL เป็น Uint8Array สำหรับใส่ใน PDF
  const pngImageBytes = await fetch(imgData).then((res) => res.arrayBuffer());
  const pngImage = await pdfDoc.embedPng(pngImageBytes);

  // วาดรูปภาพลงหน้า PDF
  page.drawImage(pngImage, {
    x: 0,
    y: 0,
    width: canvas.width,
    height: canvas.height,
  });

  // บันทึก PDF เป็น Uint8Array
  const pdfBytes = await pdfDoc.save();

  // สร้าง blob และดาวน์โหลด
  const blob = new Blob([pdfBytes], { type: "application/pdf" });
  const link = document.createElement("a");
  link.href = URL.createObjectURL(blob);
  link.download = "chart.pdf";
  link.click();
};

const selectedIds = ref([]);

const isAllSelected = computed(() => {
  return selectedIds.value.length === items.value.length;
});

const toggleSelectAll = () => {
  if (isAllSelected.value) {
    selectedIds.value = [];
  } else {
    selectedIds.value = items.value.map((emp) => emp.id);
  }
};

import JSZip from "jszip";
import { saveAs } from "file-saver";

const downloadZip = async () => {
  if (!process.client) return;
  if (!selectedIds.value.length) {
    alert("ยังไม่ได้เลือกข้อมูล");
    return;
  }

  const zip = new JSZip();

  const selectedItems = items.value.filter(
    (i) => selectedIds.value.includes(i.id) && i.status === "อนุมัติ"
  );

  for (const item of selectedItems) {
    const safeTitle = item.title
      ? item.title.replace(/[/\\?%*:|"<>]/g, "_")
      : `report_${item.id}`;
    const folderName = `${safeTitle}_${item.id}`;
    const folder = zip.folder(folderName);

    const reportText = `
หัวข้อ: ${item.title ?? "-"}
ผู้บันทึก: ${item.createdBy ?? "-"}
FC Competency: ${item.fcCompetency || "-"}
รหัสหลักสูตร: ${item.courseCode || "-"}
จำนวนชั่วโมง: ${item.hours ?? "-"}
วันที่เริ่ม: ${item.startDate ?? "-"}
วันที่สิ้นสุด: ${item.endDate ?? "-"}

รายละเอียด:
${item.textDetail ?? "-"}

ความคิดเห็นจากผู้บังคับบัญชา:
${item.comment || "-"}
`;

    folder.file("report.txt", reportText);

    try {
      const images = item.images ? JSON.parse(item.images) : [];
      for (let i = 0; i < images.length; i++) {
        const url = images[i];
        const response = await fetch(url);
        const blob = await response.blob();
        const ext = blob.type.split("/")[1] || "jpg";
        folder.file(`file${i + 1}.${ext}`, blob);
      }
    } catch (e) {
      console.warn("Error parsing images for", item.title);
    }
  }

  // สร้าง ZIP และดาวน์โหลด
  const zipBlob = await zip.generateAsync({ type: "blob" });
  saveAs(zipBlob, `selflearn_reports.zip`);
};
</script>

<style scoped>
.fade-enter-active,
.fade-leave-active {
  transition: opacity 0.3s;
}
.fade-enter-from,
.fade-leave-to {
  opacity: 0;
}

th,
td {
  text-align: center;
  vertical-align: middle;
}
</style>

<template>
  <main class="bg-gray-100">
    <div
      class="flex flex-col xl:flex-row gap-0 xl:gap-8 mx-2 xl:mx-10 min-h-screen"
    >
      <div class="flex flex-col">
        <div
          class="flex flex-col sm:flex-row gap-4 p-2 w-full mt-4 xl:mt-20 max-w-7xl"
        >
          <!-- กล่อง 1 -->
          <div class="bg-white p-4 flex-1 rounded-xl shadow-xl">
            <h1 class="text-gray-600 text-lg sm:text-xl font-bold p-2">
              จำนวนที่ยังไม่ได้อนุมัติ
            </h1>

            <div class="flex items-center gap-4 px-4 py-6">
              <i
                class="fa-solid fa-circle-exclamation text-orange-500 text-4xl sm:text-5xl"
              ></i>
              <div class="text-3xl sm:text-4xl font-bold text-gray-600">
                {{ pendingCount }}
              </div>
            </div>
          </div>

          <!-- กล่อง 2 -->
          <div class="bg-white p-4 flex-1 rounded-xl shadow-xl">
            <h1 class="text-gray-600 text-lg sm:text-xl font-bold p-2">
              จำนวนบันทึกทั้งหมด
            </h1>
            <div class="flex items-center gap-4 px-4 py-6">
              <i
                class="fa-solid fa-book-open text-blue-500 text-4xl sm:text-5xl"
              ></i>
              <div class="text-3xl sm:text-4xl font-bold text-gray-600">
                {{ totalCount }}
              </div>
            </div>
          </div>

          <!-- กล่อง 3 -->
          <div class="bg-white p-4 flex-1 rounded-xl shadow-xl">
            <h1 class="text-gray-600 text-lg sm:text-xl font-bold p-2">
              จำนวนพนักงานทั้งหมด
            </h1>
            <div class="flex items-center gap-4 px-4 py-6">
              <i
                class="fa-solid fa-people-group text-green-500 text-4xl sm:text-5xl"
              ></i>
              <div class="text-3xl sm:text-4xl font-bold text-gray-600">
                {{ employCount }}
              </div>
            </div>
          </div>
        </div>
        <div class="bg-white mb-20 mt-4 rounded-xl shadow-xl w-full max-w-7xl">
          <!-- ส่วนหัว -->
          <div class="p-4 sm:p-8">
            <h1 class="text-2xl sm:text-4xl pb-4 text-blue-900 font-semibold">
              ข้อมูลผู้ให้ข้อมูลการเรียนรู้แบบอิสระส่วนงาน
              ส่วนสนับสนุนการเรียนรู้ (MIDOO)
            </h1>
          </div>

          <!-- <main class="flex items-center justify-center p-6">
          <Dashboard />
        </main> -->

          <!-- ส่วนควบคุม -->
          <div class="w-full px-4 sm:px-8 pb-8">
            <div class="flex flex-col sm:flex-row justify-between mb-8 gap-4">
              <select
                v-model="status"
                class="border border-gray-300 rounded-lg px-4 py-2 text-sm sm:text-base"
              >
                <option value="">-- แสดงทั้งหมด --</option>
                <option
                  v-for="opt in statusFilterOptions"
                  :key="opt.value"
                  :value="opt.value"
                >
                  {{ opt.label }}
                </option>
              </select>

              <!-- ค้นหา -->
              <div class="relative w-full sm:w-auto">
                <input
                  v-model="searchText"
                  type="text"
                  placeholder="Search..."
                  class="border rounded-lg px-4 py-2 w-full sm:w-72 focus:outline-none focus:ring-2 focus:ring-blue-400 pr-8"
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

            <!-- ตาราง -->
            <h1 class="text-xl font-bold px-6 pb-4">
              {{
                statusFilter === "รออนุมัติ"
                  ? "ตารางแสดงข้อมูลจำนวนบันทึกเรียนรู้ที่ยังไม่ได้อนุมัติ"
                  : "ตารางแสดงข้อมูลจำนวนบันทึกการเรียนรู้แบบอิสระ"
              }}
            </h1>
            <div class="overflow-auto rounded-xl shadow-sm">
              <table class="min-w-full bg-gray-200 rounded-xl overflow-hidden">
                <thead>
                  <tr class="font-semibold text-base">
                    <th class="py-2 px-4 border-b">NO.</th>
                    <th class="py-2 px-4 border-b">ผู้บันทึก</th>
                    <th class="py-2 px-4 border-b">รายชื่อเรื่องที่เรียน</th>
                    <th class="py-2 px-4 border-b">Competency</th>
                    <th class="py-2 px-4 border-b">สถานะ</th>
                  </tr>
                </thead>
                <tbody>
                  <tr v-if="pagedItems.length === 0">
                    <td class="py-4 px-4 text-center" :colspan="7">
                      No entries found.
                    </td>
                  </tr>

                  <tr
                    v-for="(item, index) in pagedItems"
                    :key="item.id"
                    :class="index % 2 === 0 ? 'bg-gray-100' : 'bg-white'"
                    class="hover:bg-blue-100 transition"
                  >
                    <td class="py-3 px-4 text-center">
                      {{ (currentPage - 1) * itemsPerPage + index + 1 }}
                    </td>
                    <td class="py-3 px-4 text-center">{{ item.createdBy }}</td>
                    <td class="py-3 px-4 text-center">{{ item.title }}</td>
                    <td class="py-3 px-4 text-center">
                      {{ item.fcCompetency }}
                    </td>
                    <td class="py-2 px-4 text-center">
                      <button
                        v-if="item.status === 'รออนุมัติ'"
                        class="border-2 border-solid p-1 text-yellow-600 cursor-pointer rounded-lg hover:bg-yellow-500 hover:text-white"
                        @click="openDetailPopup(item)"
                      >
                        รออนุมัติ
                      </button>
                      <button
                        v-if="item.status === 'อนุมัติ'"
                        class="border-2 border-solid p-1 text-green-600 rounded-lg"
                      >
                        อนุมัติเรียบร้อย
                      </button>
                      <button
                        v-if="item.status === 'ไม่อนุมัติ'"
                        class="border-2 border-solid p-1 text-red-700 rounded-lg"
                      >
                        ไม่อนุมัติ
                      </button>
                    </td>
                  </tr>
                </tbody>
              </table>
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
                          <label class="w-full sm:w-52 text-left"
                            >ผู้บันทึก</label
                          >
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

                        <div
                          class="flex flex-col sm:flex-row gap-4 mb-4 items-start"
                        >
                          <label class="w-full sm:w-52 text-left pt-2"
                            >เลือกวันที่เริ่มเรียนรู้</label
                          >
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

                        <div
                          class="flex flex-col sm:flex-row gap-4 items-start"
                        >
                          <label class="w-full sm:w-52 text-left pt-2"
                            >เลือกวันที่สิ้นสุดการเรียนรู้</label
                          >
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

                        <div class="flex flex-col sm:flex-row gap-4">
                          <label class="w-full sm:w-52 text-left"
                            >Competency</label
                          >
                          <input
                            v-model="fcCompetency"
                            type="text"
                            class="border rounded-lg px-4 py-2 w-full focus:ring-2 focus:ring-blue-400 outline-none"
                            :readonly="isReadonly"
                          />
                        </div>

                        <div class="flex flex-col sm:flex-row gap-4">
                          <label class="w-full sm:w-52 text-left"
                            >รหัสหลักสูตร (ถ้ามี)</label
                          >
                          <input
                            v-model="courseCode"
                            type="text"
                            :readonly="isReadonly"
                            class="border rounded-lg px-4 py-2 w-full focus:ring-2 focus:ring-blue-400 outline-none"
                          />
                        </div>
                        <div class="flex flex-col sm:flex-row gap-4">
                          <label class="w-full sm:w-52 text-left"
                            >เลือกรูปภาพ</label
                          >
                          <div class="w-full p-6">
                            <MultiImageUploader
                              v-model="multiImages"
                              :readonly="true"
                            />
                          </div>
                        </div>
                        <div class="flex flex-col sm:flex-row gap-4">
                          <label class="w-full sm:w-52 text-left"
                            >การอนุมัติ</label
                          >
                          <div class="flex flex-col">
                            <span
                              v-if="errors.statusapprove"
                              class="text-red-600 text-sm font-semibold mb-1 block text-start"
                            >
                              * กรุณาเลือกการอนุมัติ
                            </span>
                            <select
                              v-model="statusapprove"
                              class="border rounded-lg px-4 py-2 focus:ring-2 focus:ring-blue-400 outline-none"
                              :class="{
                                'border-red-500': errors.statusapprove,
                              }"
                            >
                              <option value="" disabled>
                                -- เลือกสถานะ --
                              </option>
                              <option
                                v-for="option in statusOptions"
                                :key="option.value"
                                :value="option.value"
                                :disabled="option.disabled"
                              >
                                {{ option.label }}
                              </option>
                            </select>
                          </div>
                        </div>
                        <div class="flex flex-col sm:flex-row gap-4">
                          <label class="w-full sm:w-52 text-left"
                            >เพิ่มความคิดเห็นโดยผู้บังคับบัญชา</label
                          >
                          <div class="w-full flex flex-col">
                            <span
                              v-if="statusapprove === 'ไม่อนุมัติ'"
                              class="text-red-600 text-sm font-semibold mb-1 block text-start"
                            >
                              * กรุณากรอกความคิดเห็น
                            </span>
                            <textarea
                              placeholder="เพิ่มความคิดเห็น"
                              v-model="comment"
                              rows="6"
                              class="border rounded-lg px-4 py-2 w-full focus:ring-2 focus:ring-blue-400 outline-none"
                              :class="{
                                'border-red-500': errors.statusapprove,
                              }"
                            />
                          </div>
                        </div>
                        <div class="space-y-6">
                          <div class="flex flex-col gap-4">
                            <!-- แสดงข้อความเตือนถ้ายังไม่ติ๊ก -->
                            <div
                              v-if="showCheckWarning && !check"
                              class="mb-4 px-4 py-3 rounded bg-red-100 text-red-700 font-semibold text-base text-left border border-red-300"
                            >
                              ***
                              กรุณาติ๊กเพื่อรับรองผลการเรียนรู้แบบอิสระก่อนอนุมัติ
                              ***
                            </div>
                            <div
                              v-if="statusapprove === 'อนุมัติ'"
                              class="flex flex-col sm:flex-row gap-4 items-center"
                            >
                              <label
                                class="w-auto sm:w-auto text-left cursor-pointer"
                              >
                                <input
                                  v-model="check"
                                  type="checkbox"
                                  class="border rounded-lg w-4 h-4 focus:ring-2 focus:ring-blue-400 outline-none mr-4 cursor-pointer"
                                />
                                รับรองผลการเรียนรู้แบบอิสระ(Self-Learning)</label
                              >
                            </div>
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
                              @click="submitForm"
                              class="px-4 py-2 bg-green-500 text-white rounded-xl hover:bg-green-600 cursor-pointer"
                            >
                              บันทึก
                            </button>
                          </div>
                        </div>
                      </div>
                    </div>
                  </div>
                </div>
              </div>
            </transition>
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
          </div>
        </div>
      </div>
      <transition name="fade">
        <div
          v-if="isLoading"
          class="fixed inset-0 bg-black/50 flex items-center justify-center z-50"
        >
          <div
            class="flex flex-col items-center bg-white p-6 rounded-xl shadow-2xl"
          >
            <!-- Spinner -->
            <svg
              class="animate-spin -ml-1 mr-3 h-10 w-10 text-blue-600"
              xmlns="http://www.w3.org/2000/svg"
              fill="none"
              viewBox="0 0 24 24"
            >
              <circle
                class="opacity-25"
                cx="12"
                cy="12"
                r="10"
                stroke="currentColor"
                stroke-width="4"
              ></circle>
              <path
                class="opacity-75"
                fill="currentColor"
                d="M4 12a8 8 0 018-8v4a4 4 0 00-4 4H4z"
              ></path>
            </svg>
            <p class="text-blue-700 font-semibold text-lg">กำลังดำเนินการ...</p>
          </div>
        </div>
      </transition>
      <transition name="fade">
        <div
          v-if="showSuccessPopup"
          class="fixed inset-0 bg-black/50 flex items-center justify-center z-50"
        >
          <div
            class="bg-white rounded-xl p-8 shadow-2xl text-center max-w-sm w-full"
          >
            <i
              class="fa-regular fa-circle-check text-6xl text-green-600 p-4"
            ></i>
            <h2 class="text-xl font-semibold text-green-600 mb-4">
              ดำเนินการเสร็จสิ้น
            </h2>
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
        <ReportList api-url="/api/apro" />
      </div>
      <details class="block xl:hidden -mt-10 mb-10">
        <summary class="cursor-pointer font-semibold text-blue-900 text-lg">
          ดู Timeline
        </summary>
        <div class="mb-20 bg-white p-4 xl:p-6 rounded-xl shadow-xl max-w-6xl">
          <ReportList api-url="/api/apro" />
        </div>
      </details>
    </div>
  </main>
</template>

<script setup>
definePageMeta({
  layout: "other",
  middleware: "auth-role", // เรียกใช้ middleware
  allowedRoles: ["manager", "manager2", "admin"], // กำหนด roles ที่เข้าถึงได้
});

import { ref, computed, watch, onMounted } from "vue";
import flatPickr from "vue-flatpickr-component";
import "flatpickr/dist/flatpickr.css";
import MultiImageUploader from "@/components/MultiImageUploader.vue";
import Fuse from "fuse.js";
import ReportList from "@/components/timeline.vue";

const isLoading = ref(false);
const showPopup = ref(false);
const showSuccessPopup = ref(false);
const showCheckWarning = ref(false);

const id = ref([]);
// ================== Fetch Data ==================
const allItems = ref([]);
const items = ref([]);
const token = ref(null);
const userId = ref(null);
const role = ref(null);

async function fetchSelflearnData() {
  if (!token.value) {
    console.warn("ไม่มี token ห้ามดึงข้อมูล");
    return;
  }
  try {
    const data = await $fetch("/api/apro", {
      headers: { Authorization: `Bearer ${token.value}` },
    });

    let allData = Array.isArray(data) ? data.sort((a, b) => b.id - a.id) : [];

    allItems.value = allData;
    items.value = [...allItems.value];
  } catch (error) {
    console.error("Error fetching selflearn data:", error);
  }
}

const employCount = ref(0);
async function fetchEmployCount() {
  try {
    const data = await $fetch("/api/employ-count", {
      headers: { Authorization: `Bearer ${token.value}` },
    });

    employCount.value = data?.count || 0;
  } catch (error) {
    console.error("Error fetching employ count:", error);
  }
}
// ================== Filter & Search & Pagination==================
const searchText = ref("");
const statusFilter = ref(null);
const currentPage = ref(1);
const itemsPerPage = 10;
const currentItem = ref(null);
const fuse = computed(
  () =>
    new Fuse(allItems.value, {
      keys: ["title", "createdBy", "fcCompetency"],
      threshold: 0.3,
    })
);

watch([searchText, statusFilter, allItems], () => {
  let filtered = allItems.value;

  if (statusFilter.value) {
    filtered = filtered.filter((i) => i.status === statusFilter.value);
  }

  if (searchText.value) {
    filtered = fuse.value.search(searchText.value).map((r) => r.item);
  }

  items.value = filtered;
  currentPage.value = 1;
});

const filteredItems = computed(() => {
  if (!searchText.value) return items.value;
  return items.value.filter((item) => {
    const text = searchText.value.toLowerCase();
    return (
      item.title?.toLowerCase().includes(text) ||
      item.fcCompetency?.toLowerCase().includes(text) ||
      item.createdBy?.toLowerCase().includes(text)
    );
  });
});
const totalPages = computed(() =>
  Math.ceil(filteredItems.value.length / itemsPerPage)
);
const pagedItems = computed(() => {
  const start = (currentPage.value - 1) * itemsPerPage;
  return filteredItems.value.slice(start, start + itemsPerPage);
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
// ================== Counts ==================
const pendingCount = computed(
  () => allItems.value.filter((i) => i.status === "รออนุมัติ").length
);
const totalCount = computed(() => allItems.value.length);

// ================== Status Filter ==================
const status = ref("");
const statusapprove = ref("");
const errors = ref({ status: false });
watch(status, (val) => {
  switch (val) {
    case "อนุมัติ":
      statusFilter.value = "อนุมัติ";
      break;
    case "รออนุมัติ":
      statusFilter.value = "รออนุมัติ";
      break;
    case "ไม่อนุมัติ":
      statusFilter.value = "ไม่อนุมัติ";
      break;
    default:
      statusFilter.value = null;
  }
});
const statusFilterOptions = [
  { value: "รออนุมัติ", label: "รออนุมัติ" },
  { value: "อนุมัติ", label: "อนุมัติ" },
  { value: "ไม่อนุมัติ", label: "ไม่อนุมัติ" },
];
const statusOptions = [
  { value: "อนุมัติ", label: "อนุมัติ" },
  { value: "ไม่อนุมัติ", label: "ไม่อนุมัติ" },
];
function getStatusLabel(status) {
  if (status === "อนุมัติ") return { text: "อนุมัติ", color: "text-green-600" };
  if (status === "รออนุมัติ")
    return { text: "รออนุมัติ", color: "text-yellow-600" };
  if (status === "ไม่อนุมัติ")
    return { text: "ไม่อนุมัติ", color: "text-red-600" };
  return { text: "ไม่ทราบสถานะ", color: "text-gray-500" };
}
// ================== Popup ==================
const createdBy = ref("");
const comment = ref("");
const title = ref("");
const textDetail = ref("");
const hours = ref(null);
const startDate = ref(new Date());
const endDate = ref(new Date());
const fcCompetency = ref("");
const courseCode = ref("");
const multiImages = ref([]);
function openDetailPopup(item) {
  currentItem.value = item;
  createdBy.value = item.createdBy || "";
  title.value = item.title || "";
  textDetail.value = item.textDetail || "";
  hours.value = item.hours || null;
  startDate.value = item.startDate ? new Date(item.startDate) : new Date();
  endDate.value = item.endDate ? new Date(item.endDate) : new Date();
  fcCompetency.value = item.fcCompetency || "";
  courseCode.value = item.courseCode || "";
  statusapprove.value = item.statusapprove || "";
  comment.value = item.comment || "";

  try {
    multiImages.value = item.images ? JSON.parse(item.images) : [];
  } catch {
    multiImages.value = [];
  }

  showPopup.value = true;
  console.log("Popup opened for:", item);
}

function closePopup() {
  showPopup.value = false;
  check.value = false;
}

// ================== Approve ==================
const check = ref(false);
async function errortext() {
  // รีเซ็ต error
  alert.value = false;
  let hasError = false;
  let firstErrorRef = null;
  Object.keys(errors.value).forEach((k) => (errors.value[k] = false));

  if (!statusapprove.value) {
    errors.value.statusapprove = true;
    hasError = true;
    if (!firstErrorRef) firstErrorRef = topicRef;
  }
  if (hasError) {
    alert.value = true;
    await nextTick();
    firstErrorRef?.value?.focus(); // ✅ focus ไป input แรกที่ error
  }
  return !hasError;
}
async function submitForm() {
  const isValid = await errortext();
  if (!isValid) return;

  if (!check.value && statusapprove.value === "อนุมัติ") {
    showCheckWarning.value = true;
    return;
  }
  if (statusapprove.value === "ไม่อนุมัติ" && !comment.value) {
    errors.comment = true;
    return;
  }
  showCheckWarning.value = false;

  if (!currentItem.value) return;

  // แสดง loading
  isLoading.value = true;

  try {
    // เรียก API Approve
    const response = await $fetch(`/api/ap/${currentItem.value.id}/approve`, {
      method: "PUT",
      headers: { Authorization: `Bearer ${token.value}` },
      body: {
        status: statusapprove.value,
        comment: comment.value || "",
      },
    });

    console.log("Approval response:", response);

    // อัปเดต state ใน Vue ทันที
    const index = allItems.value.findIndex(
      (i) => i.id === currentItem.value.id
    );
    if (index !== -1) {
      allItems.value[index].status = statusapprove.value;
      allItems.value[index].comment = comment.value || "";
    }
    items.value = [...allItems.value];

    showPopup.value = false;

    setTimeout(() => {
      isLoading.value = false;
      showSuccessPopup.value = true;
      check.value = false;
      setTimeout(() => (showSuccessPopup.value = false), 950);
    }, 300);
  } catch (error) {
    console.error("Failed to approve report:", error);
  } finally {
    isLoading.value = false;
  }
}
// ================== Auth ==================
onMounted(() => {
  // ดึงข้อมูลจาก useState ก่อน
  if (process.client) {
    token.value = localStorage.getItem("token");
    userId.value = localStorage.getItem("userId");
    role.value = localStorage.getItem("role");
  }

  console.log("Auth check:", {
    token: token.value,
    userId: userId.value,
    role: role.value,
  });

  fetchSelflearnData(); // ✅ เรียกหลังจาก auth โหลดครบ
  fetchEmployCount();
});

// ================== Flatpickr Config ==================
const config = { dateFormat: "Y/m/d", disableMobile: true, clickOpens: false };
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

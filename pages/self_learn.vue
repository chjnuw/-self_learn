<template>
  <main class="bg-gray-100">
    <div class="flex items-center justify-center min-h-screen">
      <div class="bg-white my-20 rounded-xl shadow-xl w-full max-w-7xl">
        <!-- ส่วนหัว -->
        <div class="p-4 sm:p-8">
          <h1 class="text-2xl sm:text-4xl pb-4 text-blue-900 font-semibold">
            รายการบันทึกรายงานการเรียนรู้แบบอิสระ (Self-Learning)
          </h1>
          <p class="text-base">
            ระบบบันทึกรายงานการเรียนรู้แบบอิสระ (Self-Learning)
            เป็นการบันทึกข้อมูลโดยพนักงานทำการบันทึกข้อมูลการเรียนรู้ด้วยตนเองและจะทำการบันทึกประวัติเมื่อผู้บังคับบัญชา
            1 ระดับขึ้นไปทำการอนุมัติข้อมูล
          </p>
        </div>

        <!-- ส่วนควบคุม -->
        <div class="w-full px-4 sm:px-8 pb-8">
          <div class="flex flex-col lg:flex-row justify-between mb-8 gap-4">
            <!-- ปุ่ม -->
            <div class="flex items-center gap-4">
              <button
                type="button"
                class="text-white hover:text-black bg-[#22c55e] rounded-xl py-2 px-4 hover:bg-green-600 shadow-lg shadow-[#22c55e]/50 relative pl-10 cursor-pointer"
                @click="openAddPopup"
              >
                <i class="absolute left-3 top-1/3 fa-solid fa-plus"></i>
                รายงานการเรียนรู้แบบอิสระ
              </button>
            </div>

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

          <!-- ตาราง -->
          <h1 class="text-xl font-bold px-6 pb-4">
            ตารางบันทึกข้อมูลการเรียนรู้แบบอิสระ
          </h1>
          <div class="overflow-auto rounded-xl shadow-sm">
            <table class="min-w-full bg-gray-200 rounded-xl overflow-hidden">
              <thead>
                <tr class="font-semibold text-base">
                  <th class="py-2 px-4 border-b">NO.</th>
                  <th class="py-2 px-4 border-b">รายชื่อเรื่องที่เรียน</th>
                  <th class="py-2 px-4 border-b">วันที่เริ่มเรียน</th>
                  <th class="py-2 px-4 border-b">วันที่สิ้นสุดการเรียน</th>
                  <th class="py-2 px-4 border-b">สถานะ</th>
                  <th class="py-2 px-4 border-b">แก้ไข</th>
                  <th class="py-2 px-4 border-b">ลบ</th>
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
                  :key="item?.id ?? index"
                  :class="index % 2 === 0 ? 'bg-gray-100' : 'bg-white'"
                  class="hover:bg-blue-100 transition pb-8"
                >
                  <td class="py-3 px-4 text-center">
                    {{ (currentPage - 1) * itemsPerPage + index + 1 }}
                  </td>
                  <td class="py-3 px-4 text-center">{{ item?.title }}</td>
                  <td class="py-3 px-4 text-center">
                    {{ item?.startDate }}
                  </td>
                  <td class="py-3 px-4 text-center">
                    {{ item?.endDate }}
                  </td>
                  <td class="py-3 px-4 text-center">
                    <span :class="getStatusLabel(item?.status).color">
                      {{ getStatusLabel(item?.status).text }}
                    </span>
                  </td>
                  <td class="py-2 px-4 text-center">
                    <button
                      v-if="item?.status !== 'อนุมัติ'"
                      @click="editItem(item)"
                      class="text-white bg-[#F4B400] hover:bg-yellow-600 rounded px-4 py-1 cursor-pointer hover:text-black"
                    >
                      <i class="fa-solid fa-pen"></i>
                      แก้ไข
                    </button>
                  </td>
                  <td class="py-2 px-4 text-center">
                    <button
                      @click="confirmDelete(item.id)"
                      class="text-white bg-[#EF4444] hover:bg-red-700 rounded px-4 py-1 cursor-pointer hover:text-black"
                    >
                      <i class="fa-solid fa-trash"></i>
                      ลบ
                    </button>
                  </td>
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
                เพิ่มรายงานการเรียนรู้อิสระ (Self-Learning)
              </h1>
            </div>

            <div class="pt-6 px-2 sm:px-6">
              <!-- แจ้งเตือน error ด้านบน popup -->
              <div
                v-if="Object.values(errors).some(Boolean)"
                class="mb-4 px-4 py-3 rounded bg-red-100 text-red-700 font-semibold text-base text-left border border-red-300"
              >
                กรุณากรอกข้อมูลให้ครบถ้วนในช่องที่มีเครื่องหมาย
                <span class="text-red-600">*</span>
              </div>
              <div class="space-y-6">
                <div class="flex flex-col sm:flex-row gap-4">
                  <label class="w-full sm:w-52 text-left"
                    >หัวข้อรายงานการเรียนรู้แบบอิสระ</label
                  >
                  <div class="w-full flex flex-col">
                    <span
                      v-if="errors.textDetail"
                      class="text-red-600 text-sm font-semibold mb-1 block text-start"
                    >
                      * กรุณาเลือกหัวข้อ
                    </span>
                    <VueMultiselect
                      v-model="selectedTopicId"
                      :options="topicList"
                      track-by="id"
                      label="title"
                      placeholder="ค้นหาหัวข้อรายงานการเรียนรู้..."
                      :searchable="true"
                      :close-on-select="true"
                      :clear-on-select="true"
                      :allow-empty="false"
                      class="border rounded-lg py-2 w-full focus:ring-2 focus:ring-blue-400 outline-none"
                      :class="{ 'border-red-500': errors.title }"
                    >
                      <template #option="{ option }">
                        <div class="flex flex-col">
                          <span class="font-semibold text-blue-700">{{
                            option.title
                          }}</span>
                          <span class="text-xs text-gray-500">{{
                            option.fcCompetency
                          }}</span>
                        </div>
                      </template>
                    </VueMultiselect>
                  </div>
                </div>
                <div class="flex flex-col sm:flex-row gap-4">
                  <label class="w-full sm:w-52 text-left"
                    >รายละเอียดการเรียนรู้แบบอิสระ</label
                  >
                  <div class="w-full flex flex-col">
                    <span
                      v-if="errors.textDetail"
                      class="text-red-600 text-sm font-semibold mb-1 block text-start"
                    >
                      * กรุณากรอกรายละเอียด
                    </span>
                    <textarea
                      id="input-textDetail"
                      v-model="textDetail"
                      @input="markcheckTextDetail"
                      rows="6"
                      class="border rounded-lg px-4 py-2 w-full focus:ring-2 focus:ring-blue-400 outline-none"
                      :class="{ 'border-red-500': errors.textDetail }"
                    />
                  </div>
                </div>

                <div class="flex flex-col sm:flex-row gap-4 pt-2">
                  <label class="w-full sm:w-52 text-left"
                    >จำนวนชั่วโมงการเรียน</label
                  >
                  <div class="w-full flex flex-col">
                    <span
                      v-if="errors.hours"
                      class="text-red-600 text-sm font-semibold mb-1 block text-start"
                    >
                      * กรุณากรอกจำนวนชั่วโมง
                    </span>
                    <input
                      type="number"
                      min="1"
                      v-model.number="hours"
                      @input="markcheckMin"
                      class="w-full rounded-lg px-4 py-2 border border-gray-500 focus:ring-2 focus:ring-blue-300 focus:border-blue-500 outline-none"
                      :class="{ 'border-red-500': errors.hours }"
                    />
                  </div>
                </div>

                <div class="flex flex-col sm:flex-row gap-4 mb-4 items-start">
                  <label class="w-full sm:w-52 text-left pt-2"
                    >เลือกวันที่เริ่มเรียนรู้</label
                  >
                  <div class="w-full relative">
                    <span
                      v-if="errors.startDate"
                      class="text-red-600 text-sm font-semibold mb-1 block text-start"
                    >
                      * กรุณาเลือกวันที่เริ่ม
                    </span>
                    <ClientOnly>
                      <flat-pickr
                        :key="flatpickrKey"
                        id="input-startDate"
                        v-model="startDate"
                        :config="config"
                        placeholder="คลิกเพื่อเลือกวันที่"
                        class="w-full pr-10 rounded-lg px-4 py-2 border border-gray-500 focus:ring-2 focus:ring-blue-300 focus:border-blue-500 outline-none"
                        :class="{ 'border-red-500': errors.startDate }"
                      />
                    </ClientOnly>
                    <button
                      v-if="startDate"
                      @click="startDate = null"
                      class="absolute right-2 top-1/2 transform -translate-y-1/2 text-gray-500 hover:text-red-500"
                      title="ลบวันที่"
                    >
                      ✕
                    </button>
                  </div>
                </div>

                <div class="flex flex-col sm:flex-row gap-4 items-start">
                  <label class="w-full sm:w-52 text-left pt-2"
                    >เลือกวันที่สิ้นสุดการเรียนรู้</label
                  >
                  <div class="w-full relative">
                    <span
                      v-if="errors.endDate"
                      class="text-red-600 text-sm font-semibold mb-1 block text-start"
                    >
                      * กรุณาเลือกวันที่สิ้นสุด
                    </span>
                    <ClientOnly>
                      <flat-pickr
                        :key="flatpickrKey"
                        id="input-endDate"
                        v-model="endDate"
                        :config="config"
                        placeholder="คลิกเพื่อเลือกวันที่"
                        class="w-full pr-10 rounded-lg px-4 py-2 border border-gray-500 focus:ring-2 focus:ring-blue-300 focus:border-blue-500 outline-none"
                        :class="{ 'border-red-500': errors.endDate }"
                      />
                    </ClientOnly>
                    <button
                      v-if="endDate"
                      @click="endDate = null"
                      class="absolute right-2 top-1/2 transform -translate-y-1/2 text-gray-500 hover:text-red-500"
                      title="ลบวันที่"
                    >
                      ✕
                    </button>
                  </div>
                </div>
                <div class="flex flex-col sm:flex-row gap-4">
                  <label class="w-full sm:w-52 text-left">FC Competency</label>
                  <div class="w-full flex flex-col">
                    <span
                      v-if="errors.fcCompetency"
                      class="text-red-600 text-sm font-semibold mb-1 block text-start"
                    >
                      * กรุณากรอก FC Competency
                    </span>
                    <input
                      id="input-title"
                      v-model="fcCompetency"
                      type="text"
                      :readonly="true"
                      class="border rounded-lg px-4 py-2 w-full focus:ring-2 focus:ring-blue-400 outline-none"
                      :class="{ 'border-red-500': errors.fcCompetency }"
                    />
                  </div>
                </div>
                <div class="flex flex-col sm:flex-row gap-4">
                  <label class="w-full sm:w-52 text-left"
                    >รหัสหลักสูตร (ถ้ามี)</label
                  >
                  <input
                    v-model="courseCode"
                    type="text"
                    :readonly="true"
                    class="border rounded-lg px-4 py-2 w-full focus:ring-2 focus:ring-blue-400 outline-none"
                  />
                </div>

                <div class="flex flex-col sm:flex-row -space-x-[10rem]">
                  <label class="w-full sm:w-52 text-left">เลือกรูปภาพ</label>
                  <div class="w-full p-6">
                    <span
                      v-if="errors.multiImages"
                      class="text-red-600 text-sm font-semibold mb-1 block text-start justify-self-center mb-2"
                    >
                      * กรุณาแนบหลักฐานรายงานการเรียนรู้แบบอิสระ
                    </span>
                    <MultiImageUploader
                      v-model="multiImages"
                      :class="{ 'border-red-500': errors.fcCompetency }"
                    />
                  </div>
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
                  ยกเลิกการบันทึก
                </button>
                <button
                  @click="submitForm"
                  class="px-4 py-2 bg-green-500 text-white rounded-xl hover:bg-green-600 cursor-pointer"
                >
                  บันทึกรายงานการเรียนรู้แบบอิสระ
                </button>
              </div>
            </div>
          </div>
        </div>
      </div>
    </transition>
    <!-- Loading Popup -->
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
          <p class="text-blue-700 font-semibold text-lg">
            {{
              loadingMode === "delete"
                ? "กำลังลบ..."
                : loadingMode === "edit"
                ? "กำลังแก้ไข..."
                : "กำลังบันทึก..."
            }}
          </p>
        </div>
      </div>
    </transition>

    <!-- Success Popup -->
    <transition name="fade">
      <div
        v-if="showSuccessPopup"
        class="fixed inset-0 bg-black/50 flex items-center justify-center z-50"
      >
        <div
          class="bg-white rounded-xl p-8 shadow-2xl text-center max-w-sm w-full"
        >
          <i class="fa-regular fa-circle-check text-6xl text-green-600 p-4"></i>
          <h2 class="text-xl font-semibold text-green-600 mb-4">
            {{ successMessage }}
          </h2>
        </div>
      </div>
    </transition>
    <transition name="fade">
      <div
        v-if="alert"
        class="fixed inset-0 bg-black/50 flex items-center justify-center z-50"
      >
        <div
          class="bg-white rounded-xl p-8 shadow-2xl text-center max-w-sm w-full"
        >
          <h2 class="text-xl font-semibold text-blue-600 mb-4">
            กรุณากรอกข้อมูลให้ครบถ้วน
          </h2>
          <button
            @click="closealert"
            class="px-4 py-2 bg-blue-500 text-white rounded-xl hover:bg-blue-600 cursor-pointer"
          >
            ตกลง
          </button>
        </div>
      </div>
    </transition>
    <!-- Delete Popup -->
    <transition name="fade">
      <div
        v-if="showdeletePopup"
        class="fixed inset-0 bg-black/50 flex items-center justify-center z-50 gap-4"
      >
        <div
          class="bg-white rounded-xl p-8 shadow-2xl text-center max-w-sm w-full"
        >
          <i class="fa-solid fa-trash text-6xl text-red-600 p-4"></i>
          <h2 class="text-xl font-semibold text-red-600 mb-4">
            ต้องการลบข้อมูล
          </h2>
          <div class="space-x-8">
            <button
              @click="closedelete"
              class="px-4 py-2 bg-blue-500 text-white rounded-xl hover:bg-blue-600 cursor-pointer"
            >
              ยกเลิก
            </button>
            <button
              @click="deleteItem(deletingId)"
              class="px-4 py-2 bg-red-500 text-white rounded-xl hover:bg-red-600 cursor-pointer"
            >
              ยืนยัน
            </button>
          </div>
        </div>
      </div>
    </transition>
    <!-- Success Delete Popup -->
    <transition name="fade">
      <div
        v-if="deleteSuccessPopup"
        class="fixed inset-0 bg-black/50 flex items-center justify-center z-50"
      >
        <div
          class="bg-white rounded-xl p-8 shadow-2xl text-center max-w-sm w-full"
        >
          <i class="fa-regular fa-circle-check text-6xl text-green-600 p-4"></i>
          <h2 class="text-xl font-semibold text-green-600 mb-4">
            ลบข้อมูลสำเร็จ!
          </h2>
        </div>
      </div>
    </transition>
  </main>
</template>

<script setup>
// ================== ส่วน Meta & Import ==================
definePageMeta({ layout: "other" });
import { ref, computed, nextTick } from "vue";
import MultiImageUploader from "@/components/MultiImageUploader.vue";
import flatPickr from "vue-flatpickr-component";
import "flatpickr/dist/flatpickr.css";
import { useRouter } from "vue-router";
import dayjs from "dayjs";
import VueMultiselect from "vue-multiselect";
import "vue-multiselect/dist/vue-multiselect.min.css";

// ================== ส่วนตัวแปรสถานะ (State) ==================
const quantity = ref(1);
const currentPage = ref(1);
const itemsPerPage = 10;
const isLoading = ref(false);
const loadingMode = ref("save"); // "save" หรือ "delete"
const showPopup = ref(false);
const title = ref("");
const textDetail = ref("");
const today = new Date();
const startDate = ref(null);
const endDate = ref(null);
const courseCode = ref("");
const searchText = ref("");
const showSuccessPopup = ref(false);
const successMessage = ref("บันทึกสำเร็จ!"); // เพิ่มตัวแปรข้อความสำเร็จ
const deleteSuccessPopup = ref(false);
const router = useRouter();
const alert = ref(false);
const selectedItem = ref({ images: [] });
const deletingId = ref(null);
const showdeletePopup = ref(false);
const isEditing = ref(false);
const fcCompetency = ref("");

// ...existing code...

// ================== ส่วนตัวแปร error สำหรับแต่ละช่อง ==================
const errors = ref({
  title: false,
  textDetail: false,
  hours: false,
  fcCompetency: false,
  startDate: false,
  endDate: false,
});
const items = ref([]);

// ================== ส่วนข้อมูล (Data) ==================
function getToken() {
  return localStorage.getItem("token");
}
const isReadonly = ref(false);
const topicList = ref([]);
const selfLearnList = ref([]);
const selectedTopicId = ref(null);

async function loadSelfLearning() {
  try {
    const token = localStorage.getItem("token");
    const user = JSON.parse(localStorage.getItem("user") || "{}");
    const role = localStorage.getItem("role");
    if (!token) return;

    const data = await $fetch("/api/selflearn", {
      headers: { Authorization: `Bearer ${token}` },
    });

    let allData = Array.isArray(data)
      ? data.sort((a, b) => b.id - a.id) // ล่าสุดขึ้นบน
      : [];

    items.value = allData;
  } catch (err) {
    console.error("Fetch selfLearning error:", err);
  }
}

onMounted(async () => {
  await loadSelfLearning();

  // โหลด topic list เหมือนเดิม
  try {
    const token = localStorage.getItem("token");
    topicList.value = await $fetch("/api/topics", {
      headers: { Authorization: `Bearer ${token}` },
    });
  } catch (err) {
    console.error("Fetch topics error:", err);
    navigateTo("/login");
  }
});
const checkMin = ref(false);
const checkTextDetail = ref(false);
function markcheckTextDetail() {
  checkTextDetail.value = true;
}
function markcheckMin() {
  checkMin.value = true;
}
watch(selectedTopicId, (topic) => {
  if (!topic) return;

  title.value = topic.title;
  fcCompetency.value = topic.fcCompetency;
  courseCode.value = topic.courseCode;

  // ถ้า user ยังไม่แก้ textDetail/hours ให้ autofill
  if (!checkTextDetail.value) {
    textDetail.value = topic.textDetail || "";
  }
  if (!checkMin.value) {
    hours.value = topic.default_hours || null;
  }
});

// ================== ส่วนการแบ่งหน้า (Pagination) & search ==================
const filteredItems = computed(() => {
  if (!searchText.value) return items.value;
  return items.value.filter((item) => {
    const text = searchText.value.toLowerCase();
    return (
      item.title?.toLowerCase().includes(text) ||
      item.fcCompetency?.toLowerCase().includes(text)
    );
  });
});
const pagedItems = computed(() => {
  const start = (currentPage.value - 1) * itemsPerPage;
  const end = start + itemsPerPage;
  return filteredItems.value.slice(start, end);
});

const totalPages = computed(() => {
  return Math.ceil((filteredItems.value?.length || 0) / itemsPerPage);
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
const form = ref({
  id: null,
  topic_id: null,
  title: "",
  textDetail: "",
  hours: 0,
  startDate: "",
  endDate: "",
  fcCompetency: "",
  courseCode: "",
  images: [], // ต้องมี array
});
function clearForm() {
  form.value.id = null;
  form.value.topic_id = null;
  form.value.title = "";
  form.value.textDetail = "";
  form.value.hours = 0;
  form.value.startDate = "";
  form.value.endDate = "";
  form.value.fcCompetency = "";
  form.value.courseCode = "";
  form.value.images = [];

  title.value = "";
  textDetail.value = "";
  hours.value = 0;
  fcCompetency.value = "";
  startDate.value = null;
  endDate.value = null;
  courseCode.value = "";
  selectedTopicId.value = "";
  multiImages.value = [];

  checkTextDetail.value = false;
  checkMin.value = false;

}
function closePopup() {
  clearForm();
  showPopup.value = false;
}
function openAddPopup() {
  clearForm(); 
  Object.keys(errors.value).forEach((k) => (errors.value[k] = false));
  isReadonly.value = false;
  
  showPopup.value = true;
}

function closealert() {
  alert.value = false;
  // Scroll ไปยังช่องแรกที่ error
  nextTick(() => {
    const firstError = Object.keys(errors.value).find((k) => errors.value[k]);
    if (firstError) {
      const el = document.getElementById(`input-${firstError}`);
      if (el) el.scrollIntoView({ behavior: "smooth", block: "center" });
    }
  });
}

// ================== ส่วน (เพิ่ม/แก้ไข/บันทึก) ==================
function editItem(item) {
  form.value.id = item.id;
  selectedItem.value = item;

  const topic = topicList.value.find((t) => t.id === item.topic_id);

  form.value.topic_id = item.topic_id || null;
  form.value.title = topic?.title || item.title || "";
  form.value.fcCompetency = topic?.fcCompetency || "";
  form.value.courseCode = topic?.courseCode || "";

  // ถ้ามีค่าใน DB ใช้ DB, ถ้าไม่มีใช้ default topic
  textDetail.value = item.textDetail || topic?.textDetail || "";
  hours.value = item.hours ?? topic?.default_hours ?? null;

  startDate.value = item.startDate || null;
  endDate.value = item.endDate || null;

  selectedTopicId.value = topic || null;
  try {
    multiImages.value = item.images
      ? JSON.parse(item.images).map((img) => img) // เก็บเป็น string URL
      : [];
  } catch {
    multiImages.value = [];
  }
  showPopup.value = true;
}
const topicRef = ref(null);
const detailRef = ref(null);
const hoursRef = ref(null);
const startRef = ref(null);
const endRef = ref(null);
const fcRef = ref(null);
const multiImagesRef = ref(null);

async function errortext() {
  // รีเซ็ต error
  alert.value = false;
  let hasError = false;
  let firstErrorRef = null;
  Object.keys(errors.value).forEach((k) => (errors.value[k] = false));

  if (!selectedTopicId.value) {
    errors.value.title = true;
    hasError = true;
    if (!firstErrorRef) firstErrorRef = topicRef;
  }
  if (!textDetail.value) {
    errors.value.textDetail = true;
    hasError = true;
    if (!firstErrorRef) firstErrorRef = detailRef;
  }
  if (!hours.value) {
    errors.value.hours = true;
    hasError = true;
    if (!firstErrorRef) firstErrorRef = hoursRef;
  }
  if (startDate.value === null) {
    errors.value.startDate = true;
    hasError = true;
    if (!firstErrorRef) firstErrorRef = startRef;
  }
  if (endDate.value === null) {
    errors.value.endDate = true;
    hasError = true;
    if (!firstErrorRef) firstErrorRef = endRef;
  }
  if (!fcCompetency.value) {
    errors.value.fcCompetency = true;
    hasError = true;
    if (!firstErrorRef) firstErrorRef = fcRef;
  }
  if (!multiImages.value || multiImages.value.length === 0) {
    errors.value.multiImages = true;
    hasError = true;
    if (!firstErrorRef) firstErrorRef = multiImagesRef;
  }

  if (hasError) {
    alert.value = true;
    await nextTick();
    firstErrorRef?.value?.focus(); // ✅ focus ไป input แรกที่ error
  }
  return !hasError;
}

const multiImages = ref([]);
async function submitForm() {
  const isValid = await errortext();
  if (!isValid) return;

  try {
    const user = JSON.parse(localStorage.getItem("user") || "{}"); // ดึง user ปัจจุบัน
    const token = localStorage.getItem("token"); // ดึง token ใหม่

    const formData = new FormData();
    formData.append("user_id", user.id);
    formData.append("topic_id", Number(selectedTopicId.value.id).toString());
    formData.append("textDetail", textDetail.value);
    formData.append("hours", hours.value);
    formData.append("startDate", startDate.value);
    formData.append("endDate", endDate.value);
    formData.append("fcCompetency", fcCompetency.value);
    formData.append("courseCode", courseCode.value);
    console.log(selectedTopicId.value);
    multiImages.value.forEach((img) => {
      if (img instanceof File) {
        formData.append("images", img); // ไฟล์ใหม่
      } else if (typeof img === "string") {
        formData.append("existingImages[]", img); // path เดิม (string)
      } else if (img && typeof img === "object" && img.url) {
        formData.append("existingImages[]", img.url); // กรณี object { url, type }
      }
    });
    let data;
    if (form.value.id) {
      data = await $fetch(`/api/reports/${form.value.id}`, {
        method: "PUT",
        body: formData,
        headers: {
          Authorization: `Bearer ${token}`,
        },
      });
      // อัปเดต items.value
    } else {
      data = await $fetch(`/api/reports`, {
        method: "POST",
        body: formData,
        headers: {
          Authorization: `Bearer ${token}`,
        },
      });
      items.value.push(data);
    }

    loadingMode.value = form.value.id ? "edit" : "save";
    setTimeout(() => (showSuccessPopup.value = false), 950);
    await loadSelfLearning();
    showSuccessPopup.value = true;
    closePopup();
  } catch (err) {
    console.error(err);
  }
  
}

const route = useRoute();

// เมื่อหน้าโหลด, ตรวจสอบ query ?editId=
onMounted(async () => {
  await loadSelfLearning();
  await loadTopics(); // โหลด topicList ให้เสร็จ

  const editId = route.query.editId;
  if (editId) {
    const itemToEdit = items.value.find(item => item.id == editId);
    if (itemToEdit) {
      editItem(itemToEdit);
    }
  }
});

async function loadTopics() {
  const token = localStorage.getItem("token");
  topicList.value = await $fetch("/api/topics", {
    headers: { Authorization: `Bearer ${token}` },
  });
}
// ================== ลบข้อมูล ==================
function closedelete() {
  showdeletePopup.value = false;
}

function confirmDelete(id) {
  deletingId.value = id;
  showdeletePopup.value = true;
}

async function deleteItem(id) {
  showdeletePopup.value = false;
  isLoading.value = true;
  loadingMode.value = "delete";

  try {
    console.log("Deleting id:", id);
    await $fetch(`/api/reports/${id}`, {
      method: "DELETE",
      headers: {
        Authorization: `Bearer ${localStorage.getItem("token")}`,
      },
    });
    items.value = items.value.filter((item) => item.id !== id);
    deleteSuccessPopup.value = true;
    await loadSelfLearning();
    setTimeout(() => (deleteSuccessPopup.value = false), 950);
  } catch (err) {
    console.error("Error deleting:", err);
  } finally {
    isLoading.value = false;
  }
}

// ================== ส่วนฟังก์ชันช่วยเหลือ (Utils) ==================
function getStatusLabel(status) {
  if (status === "อนุมัติ") {
    return { text: "อนุมัติ", color: "text-green-600" };
  } else if (status === "รออนุมัติ") {
    return { text: "รออนุมัติ", color: "text-yellow-600" };
  } else if (status === "ไม่อนุมัติ") {
    return { text: "ไม่อนุมัติ", color: "text-red-700" };
  } else {
    return { text: "ไม่ทราบสถานะ", color: "text-gray-500" };
  }
}
const hours = ref(0);

function onFileChange(e) {
  const file = e.target.files[0];
  if (file) {
    console.log("เลือกรูป:", file.name);
  }
}
const config = {
  dateFormat: "Y/m/d",
  defaultDate: null,
  disableMobile: true,
  // ถ้าอยากใช้ภาษาไทย ให้ติดตั้ง locale เพิ่ม
};

const flatpickrKey = ref(0);

onMounted(() => {
  if (process.client) {
    setTimeout(() => {
      flatpickrKey.value++;
    }, 300); // รอ DOM render
  }
});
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

:deep(.multiselect__select) {
  right: 1rem !important; /* ขยับลูกศรไปทางขวา */
  left: auto !important;
  top: 50% !important;
  transform: translateY(-50%);
  transition: transform 0.3s;
}
:deep(.multiselect__tags) {
  border: none !important;
  box-shadow: none !important;
  background: transparent !important;
}
:deep(.multiselect.multiselect--active .multiselect__select) {
  transform: translateY(-50%) rotate(180deg);
}
:deep(.multiselect__input),
:deep(.multiselect__single) {
  font-size: 1rem;
  color: #000000 !important; /* เพิ่มขนาดตัวอักษร */
}
:deep(.multiselect__placeholder) {
  color: #4c4646 !important; /* เปลี่ยนสี placeholder เป็นน้ำเงินเข้ม */
  font-size: 1rem; /* เพิ่มขนาดตัวอักษร */
}
:deep(.multiselect__placeholder) {
  padding-left: 0.5rem;
}
</style>

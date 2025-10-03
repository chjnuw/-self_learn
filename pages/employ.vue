<template>
  <main class="bg-gray-100">
    <div class="flex items-center justify-center min-h-screen">
      <div class="bg-white mb-20 mt-4 rounded-xl shadow-xl w-full max-w-7xl">
        <!-- ส่วนหัว -->
        <div class="p-4 sm:p-8">
          <h1 class="text-2xl sm:text-4xl pb-4 text-blue-900 font-semibold">
            ตารางพนักงาน
          </h1>
        </div>

        <!-- ส่วนควบคุม -->
        <div class="w-full px-4 sm:px-8 pb-8">
          <div class="flex flex-col sm:flex-row justify-end mb-8 gap-4">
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
          <div class="flex flex-wrap justify-between">
            <h1 class="text-xl font-bold px-6 pb-4">ตารางแสดงข้อมูลพนักงาน</h1>
            <div class="px-4 pb-4">
              <!-- <input
                type="checkbox"
                class="border rounded-lg w-4 h-4 focus:ring-2 focus:ring-blue-400 outline-none mr-4 cursor-pointer"
                :checked="isAllSelected"
                @change="toggleSelectAll"
              />
              เลือกพนักงานทั้งหมด -->
            </div>
          </div>
          <!-- ตาราง -->
          <div class="overflow-auto rounded-xl shadow-sm">
            <table class="min-w-full bg-gray-200 rounded-xl overflow-hidden">
              <thead>
                <tr class="font-semibold text-base">
                  <th class="py-2 px-4 border-b">NO.</th>
                  <th class="py-2 px-4 border-b">รายชื่อ</th>
                  <th class="py-2 px-4 border-b">รหัสพนักงาน</th>
                  <!-- <th class="py-2 px-4 border-b"></th> -->
                </tr>
              </thead>
              <tbody>
                <tr v-if="pagedItems.length === 0">
                  <td class="py-4 px-4 text-center" :colspan="3">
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
                  <td class="py-3 px-4 text-center">{{ item.Em_Name }}</td>
                  <td class="py-3 px-4 text-center">{{ item.code }}</td>

                  <!-- <td class="py-2 px-4">
                    <input
                      type="checkbox"
                      class="text-white bg-blue-500 hover:bg-blue-600 rounded px-4 py-1 cursor-pointer hover:text-black w-4 h-4"
                      :value="item.id"
                      v-model="selectedIds"
                    />
                  </td> -->
                </tr>
              </tbody>
            </table>
          </div>

          <!-- <div class="justify-self-center p-4 mt-6">
            <button
              @click="downloadZip"
              :disabled="selectedIds.length === 0"
              class="px-4 py-2 rounded-xl text-white transition-all cursor-pointer bg-green-600 hover:bg-green-700 disabled:bg-gray-400 disabled:cursor-not-allowed"
            >
              ดาวน์โหลด ZIP
            </button>
          </div> -->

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
  </main>
</template>

<script setup>
// ================== ส่วน Meta & Import ==================
definePageMeta({
  layout: "other",
  middleware: "auth-role", // เรียกใช้ middleware
  allowedRoles: ["manager", "manager2", "admin"], // กำหนด roles ที่เข้าถึงได้
});
import { ref, computed, reactive, onMounted } from "vue";
import flatPickr from "vue-flatpickr-component";
import "flatpickr/dist/flatpickr.css";
import Swal from "sweetalert2";
import dashboard from "~/components/pieboard.vue";
import { PDFDocument } from "pdf-lib";
import html2canvas from "html2canvas";

// ================== ส่วนตัวแปรสถานะ (State) ==================
const currentPage = ref(1);
const itemsPerPage = 10;
const searchText = ref("");
const selectedItem = ref(null);
const showPopup = ref(false);

function filterPending() {
  statusFilter.value = "approved";
  currentPage.value = 1;
}
const auth = useState("auth");
// ================== ส่วนข้อมูล (Data) ==================
// ดึงข้อมูลจาก API ด้วย useAsyncData (ทำงานทั้ง SSR + Client)
const employees = ref([]);
onMounted(async () => {
  try {
    const token = auth.value?.token || localStorage.getItem("token");
    const data = await $fetch("/api/employee", {
      headers: { Authorization: `Bearer ${token}` },
    });
    items.value = data;
  } catch (err) {
    console.error("Error fetching employees:", err);
  }
});

// ใช้ computed เพื่อ map ค่าเป็น Items
const Items = computed(() => employees.value || []);

const getStatusLabel = (status) => {
  switch (status) {
    case "approved":
      return { text: "อนุมัติแล้ว", color: "text-green-600" };
    case "pending":
      return { text: "รออนุมัติ", color: "text-yellow-600" };
    case "rejected":
      return { text: "ไม่อนุมัติ", color: "text-red-600" };
    default:
      return { text: "ไม่ระบุสถานะ", color: "text-gray-600" };
  }
};
// ================== ค่าของ Dropdown ==================
const isReadonly = ref(false);
const fcCompetency = ref("");

// ================== ส่วนควบคุมการแสดงผล/เปลี่ยนหน้า&search ==================
const items = ref([]);

const filteredItems = computed(() => {
  if (!searchText.value) return items.value;
  const text = searchText.value.toLowerCase();
  return items.value.filter((item) => {
    const name = item.Em_Name?.toString().toLowerCase() || "";
    const code = (item.code || "").toString().toLowerCase();
    return name.includes(text) || code.includes(text);
  });
});

const pagedItems = computed(() => {
  const start = (currentPage.value - 1) * itemsPerPage;
  return filteredItems.value.slice(start, start + itemsPerPage);
});

const totalPages = computed(() => {
  return Math.ceil(filteredItems.value.length / itemsPerPage);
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

// ================== ส่วนควบคุมการแสดงผล/เปลี่ยนหน้า popup ==================
const pcurrentPage = ref(1);
const pitemsPerPage = 5;
const ppagedItems = computed(() => {
  const filteredItems = allItems.value.filter((item) => {
    return (
      item.createdBy.toLowerCase().includes(searchText.value.toLowerCase()) ||
      item.title.toLowerCase().includes(searchText.value.toLowerCase())
    );
  });

  const start = (pcurrentPage.value - 1) * pitemsPerPage;
  return filteredItems.slice(start, start + pitemsPerPage);
});
const pcoreItems = computed(() => {
  const filtered = allItems.value.filter(
    (item) =>
      item.fcCompetency === "competency1" ||
      item.fcCompetency === "competency2" ||
      item.fcCompetency === "competency3"
  );
  const start = (pcurrentPage.value - 1) * pitemsPerPage;
  return filtered.slice(start, start + pitemsPerPage);
});

const pselfLearningItems = computed(() => {
  const filtered = allItems.value.filter(
    (item) => item.fcCompetency === "competency4"
  );
  const start = (pcurrentPage.value - 1) * pitemsPerPage;
  return filtered.slice(start, start + pitemsPerPage);
});
const totalcoreItems = computed(
  () =>
    // filter core items ทั้งหมด
    allItems.value.filter(
      (item) =>
        item.fcCompetency === "competency1" ||
        item.fcCompetency === "competency2" ||
        item.fcCompetency === "competency3"
    ).length
);
const totalselfLearningItems = computed(
  () =>
    allItems.value.filter((item) => item.fcCompetency === "competency4").length
);

function pprevPage() {
  if (pcurrentPage.value > 1) pcurrentPage.value--;
}
function pnextPage() {
  if (pcurrentPage.value < ptotalPages.value) pcurrentPage.value++;
}

// ================== ส่วนควบคุม Popup ==================
function closePopup() {
  showPopup.value = false;
  check.value = false;
}
function openDetailPopup(item) {
  selectedItem.value = { ...item };
  showPopup.value = true;
}

import Fuse from "fuse.js";

const fuseOptions = {
  keys: ["title", "createdBy", "fcCompetency"],
  threshold: 0.3,
};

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
  link.download = "แผนภูมิ.pdf";
  link.click();
};

import JSZip from "jszip";
import { saveAs } from "file-saver";

const downloadZip = async () => {
  if (!selectedIds.value || selectedIds.value.length === 0) {
    alert("กรุณาเลือกพนักงานก่อนดาวน์โหลด");
    return;
  }

  const zip = new JSZip();

  function sanitizeFolderName(name) {
    return name
      .replace(/[\/\\:\*\?"<>\|]/g, "") // ลบอักขระที่ไม่อนุญาตในชื่อโฟลเดอร์
      .trim();
  }

  for (const id of selectedIds.value) {
    const user = Items.value.find((i) => i.id === id);
    if (!user) continue;

    // โฟลเดอร์หลักของแต่ละพนักงาน
    const userFolder = zip.folder(`${user.name}_${user.code}`);

    const usedReportNames = new Set();

    for (let r = 0; r < (user.reports?.length || 0); r++) {
      const report = user.reports[r];
      if (!report) continue;

      // สร้างโฟลเดอร์รายงานที่แยกต่างหาก
      let folderName = report.title
        ? sanitizeFolderName(report.title)
        : `report_${r + 1}`;

      let originalName = folderName;
      let suffix = 1;
      while (usedReportNames.has(folderName)) {
        folderName = `${originalName}_${suffix}`;
        suffix++;
      }
      usedReportNames.add(folderName);

      const reportFolder = userFolder.folder(folderName);

      // สร้างไฟล์ report.txt ในโฟลเดอร์รายงาน
      const reportText = `
หัวข้อ: ${report.title ?? "-"}
ผู้บันทึก: ${report.createdBy ?? "-"}
FC Competency: ${report.fcCompetency || "-"}
รหัสหลักสูตร: ${report.courseCode || "-"}
จำนวนชั่วโมง: ${report.number ?? "-"}
วันที่เริ่ม: ${report.start ?? "-"}
วันที่สิ้นสุด: ${report.end ?? "-"}

วันที่ส่งรายงาน: ${report.createdAt ?? "-"}

รายละเอียด:
${report.textDetail ?? "-"}

ความคิดเห็นจากผู้บังคับบัญชา:
${report.comment || "-"}
      `.trim();

      reportFolder.file("รายงานการเรียนรู้", reportText);

      // สร้างโฟลเดอร์ images ภายในโฟลเดอร์รายงาน
      const imageFolder = reportFolder.folder("รูปภาพ");

      // เพิ่มรูปในโฟลเดอร์ images
      for (let i = 0; i < (report.images?.length || 0); i++) {
        try {
          const url = report.images[i];
          if (!url) continue;

          if (url.startsWith("data:image")) {
            // base64 data URL
            const base64Data = url.split(",")[1];
            const mimeMatch = url.match(/data:(image\/.+);base64/);
            const mime = mimeMatch ? mimeMatch[1] : "image/png";
            const ext = mime.split("/")[1];
            imageFolder.file(`file${i + 1}.${ext}`, base64Data, {
              base64: true,
            });
          } else {
            // URL ปกติ ให้ fetch และเก็บเป็น Blob
            const response = await fetch(url);
            if (!response.ok) throw new Error("Failed to fetch image");
            const blob = await response.blob();
            const ext = blob.type.split("/")[1] || "png";
            imageFolder.file(`file${i + 1}.${ext}`, blob);
          }
        } catch (err) {
          console.warn("โหลดรูปไม่ได้:", report.images[i], err);
        }
      }
    }
  }

  // สร้างไฟล์ ZIP และดาวน์โหลด
  const zipBlob = await zip.generateAsync({ type: "blob" });
  saveAs(zipBlob, "รายงานพนักงาน.zip");
};

// checkbox
const selectedIds = ref([]);
const courseCode = ref("");

const isAllSelected = computed(() => {
  return selectedIds.value.length === Items.value.length;
});

const toggleSelectAll = () => {
  if (isAllSelected.value) {
    selectedIds.value = [];
  } else {
    selectedIds.value = Items.value.map((emp) => emp.id);
  }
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

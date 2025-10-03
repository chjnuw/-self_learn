<template>
  <div class="p-6 space-y-6">
    <!-- เลือกช่วงเวลา -->
    <div class="mb-4">
      <label class="font-semibold mr-2">เลือกช่วงเวลา:</label>
      <select v-model="selectedRange" class="border px-2 py-1 rounded">
        <option value="1m">1 เดือน</option>
        <option value="3m">3 เดือน</option>
        <option value="6m">6 เดือน</option>
        <option value="1y">1 ปี</option>
      </select>
    </div>
    <div>
      <h2 class="text-xl font-bold text-blue-600 mb-2">📅 รายงาน วันนี้</h2>
      <ul class="border-l-4 border-blue-500 pl-4 space-y-4">
        <li v-for="item in todayItems " :key="item.id">
          <div class="text-sm text-gray-700">
            <span class="font-semibold text-blue-700">{{
              item.createdBy
            }}</span>
            บันทึก
            <span class="font-medium">{{ item.title }}</span>
            <span class="text-xs text-gray-500"
              ><br />เมื่อ {{ dayjs(item.createdAt).format("HH:mm") }}</span
            >
          </div>
        </li>
        <li v-if="filteredItems.length === 0" class="text-gray-400 text-sm">
          ไม่มีรายการวันนี้
        </li>
      </ul>
    </div>

    <div>
      <h2 class="text-xl font-bold text-green-600 mb-2">
        📅 รายงาน ({{ rangeLabel }})
      </h2>
      <ul class="border-l-4 border-green-500 pl-4 space-y-4">
        <li v-for="item in filteredItems" :key="item.id">
          <div class="text-sm text-gray-700">
            <span class="font-semibold text-green-700">{{
              item.createdBy
            }}</span>
            บันทึก
            <span class="font-medium">{{ item.title }}</span>
            <span class="text-xs text-gray-500">
              <br />
              เมื่อ
              {{ dayjs(item.createdAt).format("D MMM YYYY HH:mm") }}
            </span>
          </div>
        </li>
        <li v-if="filteredItems.length === 0" class="text-gray-400 text-sm">
          ไม่มีรายการในช่วงเวลานี้
        </li>
      </ul>
    </div>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from "vue";
import dayjs from "dayjs";

const allItems = ref([]);
const selectedRange = ref("1m");
const token = ref(null);
// Fetch ข้อมูลจาก API
const props = defineProps({
  apiUrl: { type: String, required: true },
  approveApi: { type: String, required: false } // optional
});
const fetchReports = async () => {
  if (!token.value) {
    alert("กรุณาเข้าสู่ระบบก่อน");
    return;
  }
  try {
    const data = await $fetch(props.apiUrl, {
      headers: {
        Authorization: `Bearer ${token.value}`
      }
    });
    allItems.value = data || [];
  } catch (err) {
    console.error("Failed to fetch reports:", err);
  }
};

onMounted(() => {
    if (process.client) {
    // โหลด token เฉพาะฝั่ง client
    const user = useUser?.();
    token.value = user?.value?.token || localStorage.getItem("token");
    fetchReports();
  }
});

const rangeLabel = computed(() => {
  switch (selectedRange.value) {
    case "1m": return "1 เดือนล่าสุด";
    case "3m": return "3 เดือนล่าสุด";
    case "6m": return "6 เดือนล่าสุด";
    case "1y": return "1 ปีล่าสุด";
    default: return "";
  }
});

// ฟิลเตอร์ตามช่วงเวลา
const filteredItems = computed(() => {
  const now = dayjs();
  const monthsAgoMap = { "1m": 1, "3m": 3, "6m": 6, "1y": 12 };
  const months = monthsAgoMap[selectedRange.value] || 1;

  return allItems.value.filter(item =>
    item.createdAt && dayjs(item.createdAt).isAfter(now.subtract(months, "month"))
  ).sort((a, b) => dayjs(b.createdAt).valueOf() - dayjs(a.createdAt).valueOf());
});

// ฟิลเตอร์วันนี้
const todayItems = computed(() => {
  const today = dayjs();
  return allItems.value.filter(item =>
    item.createdAt && dayjs(item.createdAt).isSame(today, "day")
  ).sort((a, b) => dayjs(b.createdAt).valueOf() - dayjs(a.createdAt).valueOf());
});

// ฟังก์ชันอนุมัติ
const approveReport = async (item) => {
  try {
    const response = await $fetch(`/api/ap/${item.id}/approve`, {
      method: "PUT",
      body: { comment: "" },
      headers: {
        Authorization: `Bearer ${token}`
      }
     // สามารถส่ง comment เพิ่มได้
    });

    console.log("Approval response:", response);

    // อัปเดต state ทันที
    const index = allItems.value.findIndex(i => i.id === item.id);
    if (index !== -1) {
      allItems.value[index].status = "อนุมัติ";
      allItems.value[index].comment = response.updated.comment || "";
    }
  } catch (err) {
    console.error("Failed to approve report:", err);
    alert("เกิดข้อผิดพลาดในการอนุมัติ กรุณาลองอีกครั้ง");
  }
};
</script>
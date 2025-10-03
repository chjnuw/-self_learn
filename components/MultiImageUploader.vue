<template>
  <div
    class="w-full max-w-3xl mx-auto p-4 border-2 border-dashed rounded-xl bg-white hover:border-blue-400 transition-all duration-300 relative cursor-pointer"
    @dragover.prevent="!props.readonly && (isDragging = true)"
    @dragleave.prevent="!props.readonly && (isDragging = false)"
    @drop.prevent="!props.readonly && handleDrop($event)"
    @click="!props.readonly && triggerFileInput()"
    :class="{
      'cursor-pointer': !props.readonly,
      'border-blue-400 bg-blue-50': isDragging,
    }"
  >
    <!-- กล่องแสดง image -->
    <div class="flex flex-wrap gap-4">
      <div
        v-for="(img, index) in images"
        :key="index"
        class="relative w-32 h-32 sm:w-58 sm:h-58 rounded-lg border-auto overflow-hidden"
      >
        <!-- ถ้าเป็นรูป -->
        <a
          v-if="
            typeof img === 'string' || (img.type && !img.type.includes('pdf'))
          "
          :href="typeof img === 'string' ? img : img.url"
          target="_blank"
          @click.stop
          class="block w-full h-full"
        >
          <img
            :src="typeof img === 'string' ? img : img.url"
            class="w-full h-full object-cover"
          />
        </a>
        <!-- ถ้าเป็น PDF -->
        <div
          v-else
          @click.stop
          class="flex items-center justify-center w-full h-full bg-red-50 relative"
        >
          <!-- SVG ไอคอน PDF -->
          <svg
            xmlns="http://www.w3.org/2000/svg"
            class="w-12 h-12 text-red-600"
            fill="currentColor"
            viewBox="0 0 24 24"
          >
            <path
              d="M6 2a2 2 0 0 0-2 2v16c0 1.1.9 2 2 
         2h12a2 2 0 0 0 2-2V8l-6-6H6zm7 
         1.5L18.5 9H13V3.5zM8 13h1.5a1.5 1.5 0 
         0 1 0 3H8v-3zm3 0h1a2 2 0 1 1 0 
         4h-1v-4zm4 0h2v1h-1v.5h1v1h-1V17h-1v-4z"
            />
          </svg>

          <!-- ถ้าเป็น PDF
          <div
            v-else
            @click.stop
            class="flex items-center justify-center w-full h-full"
          >
            <embed
              :src="typeof img === 'string' ? img : img.url"
              class="w-auto h-auto object-cover"
            />
            <a
              :href="typeof img === 'string' ? img : img.url"
              target="_blank"
              class="absolute inset-0"
              style="z-index: 10"
            ></a>
          </div> -->
          
          <!-- ลิงก์ไปเปิด PDF จริง -->
          <a
            :href="typeof img === 'string' ? img : img.url"
            target="_blank"
            class="absolute inset-0"
            title="เปิดไฟล์ PDF"
          ></a>
        </div>

        <button
          v-if="!props.readonly"
          class="absolute top-1 right-1 bg-white bg-opacity-80 hover:bg-opacity-100 rounded-full w-6 h-6 flex items-center justify-center text-red-500 text-sm font-bold shadow"
          @click.stop="removeImage(index)"
          title="ลบไฟล์"
        >
          ✕
        </button>
      </div>
      <!-- เมื่อมีรูปแสดงช่องที่มีรูป+ -->
      <div
        v-if="images.length > 0 && !props.readonly"
        class="text-center text-gray-400"
      >
        <p
          class="w-32 h-32 sm:w-58 sm:h-58 text-4xl bg-gray-200 hover:bg-gray-300 rounded-xl flex items-center justify-center"
        >
          +
        </p>
      </div>
    </div>

    <!-- ถ้ายังไม่มีรูป แสดงข้อความแนะนำ -->
    <div
      v-if="images.length === 0 && !props.readonly"
      class="text-center text-gray-400 py-10"
    >
      <p class="text-lg">
        ลากไฟล์รูป (jpg, png) หรือ PDF มาวาง หรือคลิกเพื่อเลือก
      </p>
      <p class="text-sm text-gray-300">สามารถเพิ่มได้ไม่จำกัดจำนวน</p>
    </div>

    <!-- input ซ่อน -->
    <input
      v-if="!props.readonly"
      type="file"
      ref="fileInput"
      multiple
      accept="image/jpeg,image/png,application/pdf"
      class="hidden"
      @change="handleFileChange"
    />
  </div>
</template>

<script setup>
import { ref, watch, defineProps, defineEmits, onMounted } from "vue";

const props = defineProps({
  modelValue: {
    type: Array,
    default: () => [], // File[] หรือ {url, type} หรือ string
  },
  readonly: {
    type: Boolean,
    default: false,
  },
});

const emit = defineEmits(["update:modelValue"]);

const images = ref([]); // {url, type, file?}
const existingImages = ref([]);
const filesList = ref([]);
const fileInput = ref(null);
const isDragging = ref(false);

const allowedTypes = ["image/jpeg", "image/png", "application/pdf"];

const previewUrl = (file) => {
  if (file instanceof File) {
    return URL.createObjectURL(file); // ถ้าเป็นไฟล์ใหม่
  }
  return file; // ถ้าเป็น path เดิมใน DB
};

const triggerFileInput = () => {
  if (props.readonly) return;
  fileInput.value?.click();
};

const handleFileChange = (e) => {
  const files = Array.from(e.target.files);
  addFiles(files);
};

const handleDrop = (e) => {
  e.preventDefault();
  isDragging.value = false;
  if (props.readonly) return;
  const files = Array.from(e.dataTransfer.files);
  addFiles(files);
};

const addFiles = (files) => {
  files.forEach((file) => {
    if (!allowedTypes.includes(file.type)) return;
    filesList.value.push(file);
    images.value.push({
      url: URL.createObjectURL(file),
      type: file.type === "application/pdf" ? "pdf" : "image",
      file,
    });
  });
  emit("update:modelValue", [...existingImages.value, ...filesList.value]);
};

const removeImage = (index) => {
  const img = images.value[index];
  if (img.file) {
    // ไฟล์ใหม่
    filesList.value.splice(filesList.value.indexOf(img.file), 1);
  } else {
    // ไฟล์เดิม
    existingImages.value.splice(
      existingImages.value.indexOf(img.url || img),
      1
    );
  }
  images.value.splice(index, 1);
  emit("update:modelValue", [...existingImages.value, ...filesList.value]);
};

onMounted(() => {
  const initialImages = props.modelValue
    .map((item) => {
      if (item instanceof File) {
        filesList.value.push(item);
        return {
          url: URL.createObjectURL(item),
          type: item.type === "application/pdf" ? "pdf" : "image",
          file: item,
        };
      }
      if (typeof item === "string") {
        existingImages.value.push(item);
        return { url: item, type: item.endsWith(".pdf") ? "pdf" : "image" };
      }
      if (item && typeof item === "object" && item.url) {
        existingImages.value.push(item);
        return {
          url: item.url,
          type: item.type || (item.url.endsWith(".pdf") ? "pdf" : "image"),
        };
      }
      return null;
    })
    .filter(Boolean);

  images.value = initialImages;
});
</script>

<style scoped></style>

<template>
  <transition name="fade" class="transition-all duration-2000">
    <div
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

              <div class="flex flex-col sm:flex-row gap-4 items-start">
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
                <label class="w-full sm:w-52 text-left">FC Competency</label>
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
                <label class="w-full sm:w-52 text-left">เลือกรูปภาพ</label>
                <div class="w-full p-6">
                  <MultiImageUploader v-model="multiImages" :readonly="true" />
                </div>
              </div>
              <div class="flex flex-col sm:flex-row gap-4">
                <label class="w-full sm:w-52 text-left">อนุมัติ</label>

                <select
                  v-model="status"
                  class="border rounded-lg px-4 py-2 focus:ring-2 focus:ring-blue-400 outline-none"
                  :class="{ 'border-red-500': errors.status }"
                >
                  <option
                    v-for="option in statusOptions"
                    :key="option.value"
                    :value="option.value"
                    :disabled="option.disabled"
                  >
                    {{ option.label }}
                  </option>
                </select>
                <span
                  v-if="errors.status"
                  class="text-red-600 text-sm font-semibold"
                >
                  * กรุณาเลือกสถานะ
                </span>
              </div>
              <div class="flex flex-col sm:flex-row gap-4">
                <label class="w-full sm:w-52 text-left"
                  >เพิ่มความคิดเห็นโดยผู้บังคับบัญชา</label
                >
                <textarea
                  v-model="comment"
                  rows="6"
                  class="border rounded-lg px-4 py-2 w-full focus:ring-2 focus:ring-blue-400 outline-none"
                />
              </div>

              <div class="space-y-6">
                <div class="flex flex-col gap-4">
                  <!-- แสดงข้อความเตือนถ้ายังไม่ติ๊ก -->
                  <div
                    v-if="showCheckWarning && !check"
                    class="mb-4 px-4 py-3 rounded bg-red-100 text-red-700 font-semibold text-base text-left border border-red-300"
                  >
                    *** กรุณาติ๊กเพื่อรับรองผลการเรียนรู้แบบอิสระก่อนอนุมัติ ***
                  </div>
                  <div
                    v-if="status  === 'อนุมัติ'"
                    class="flex flex-col sm:flex-row gap-4 items-center"
                  >
                    <label class="w-auto sm:w-auto text-left cursor-pointer">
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
</template>
<script setup>
import { ref, watch } from "vue";
import MultiImageUploader from "@/components/MultiImageUploader.vue";
import FlatPickr from "vue-flatpickr-component";

const status = ref("");
const errors = ref({ status: false });

const statusOptions = [
  { value: "", disabled: true, label: "--- เลือกสถานะ ---" },
  { value: "อนุมัติ", label: "อนุมัติ" },
  { value: "ไม่อนุมัติ", label: "ไม่อนุมัติ" },
];
</script>
<style scoped></style>

import { ref, onMounted } from "vue";
import type { User } from '~/types/auth'

export const currentUser = ref<User | null>(null);

export function useUser() {
  if (process.client && !currentUser.value) {
    const stored = localStorage.getItem("user");
    if (stored) currentUser.value = JSON.parse(stored);
  }
  return currentUser;
}

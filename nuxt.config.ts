// https://nuxt.com/docs/api/configuration/nuxt-config
import tailwindcss from "@tailwindcss/vite";

export default defineNuxtConfig({
  compatibilityDate: "2025-05-15",
  devtools: { enabled: true },
  css: [
    "@fortawesome/fontawesome-free/css/all.min.css",
    "~/assets/css/main.css",
  ],

  vite: {
    plugins: [tailwindcss()],
  },

  app: {
    head: {
      title: "Self Learning",
      link: [
        { rel: "icon", type: "image/png", href: "/ntpic.png" },
      ],
    },
  },
});

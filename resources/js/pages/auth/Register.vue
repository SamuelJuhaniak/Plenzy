<script setup lang="ts">
import 'vue-sonner/style.css'
import RegisterForm from '@/components/RegisterForm.vue'
import { onMounted } from 'vue'
import { Link, usePage } from '@inertiajs/vue3'
import { ArrowLeft } from '@lucide/vue'
import { Button } from '@/components/ui/button'
import { Toaster } from '@/components/ui/sonner'
</script>

<template>
  <div class="flex min-h-svh w-full items-center justify-center p-6 md:p-10">
    <div class="w-full max-w-3xl">
      <RegisterForm />
      <div class="mt-4 flex justify-center">
        <Button as-child variant="ghost" class="text-muted-foreground">
          <Link href="/">
            <ArrowLeft class="size-4" />
            Back to home page
          </Link>
        </Button>
      </div>
    </div>
    <Toaster position="bottom-right" />
  </div>
</template>



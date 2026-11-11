<script setup lang="ts">
import { onMounted } from 'vue'
import { Link, usePage } from '@inertiajs/vue3'
import { ArrowLeft } from '@lucide/vue'
import { toast } from 'vue-sonner'
import 'vue-sonner/style.css'
import { Toaster } from '@/components/ui/sonner'
import { Button } from '@/components/ui/button'
import LoginForm from '@/components/LoginForm.vue'

const page = usePage<{ password_changed: boolean }>()

onMounted(() => {
  if (page.props.password_changed) {
    toast.success('Password updated', { description: 'Please sign in with your new password.' })
  }
})
</script>

<template>
  <div class="flex min-h-svh w-full items-center justify-center p-6 md:p-10">
    <div class="w-full max-w-2xl">
      <LoginForm />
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

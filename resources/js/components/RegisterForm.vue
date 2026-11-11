<script setup lang="ts">
import { computed, onBeforeUnmount, ref } from 'vue'
import { useForm } from '@inertiajs/vue3'
import { toast } from 'vue-sonner'
import { Avatar, AvatarFallback, AvatarImage } from '@/components/ui/avatar'
import { Button } from '@/components/ui/button'
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from '@/components/ui/card'
import { Field, FieldDescription, FieldGroup, FieldLabel } from '@/components/ui/field'
import { Input } from '@/components/ui/input'

const form = useForm({
  first_name: '',
  last_name: '',
  email: '',
  password: '',
  password_confirmation: '',
  avatar: null as File | null,
})
const imageUrl = ref('')

const initials = computed(() => {
  const first = form.first_name.trim().charAt(0)
  const last = form.last_name.trim().charAt(0)
  return (first + last).toUpperCase() || '?'
})

function selectImage(event: Event) {
  const input = event.target as HTMLInputElement
  const file = input.files?.[0]
  form.avatar = file || null

  if (imageUrl.value) URL.revokeObjectURL(imageUrl.value)
  imageUrl.value = file && file.type.startsWith('image/') ? URL.createObjectURL(file) : ''
}

function submit() {
  form.post('/register', {
    forceFormData: true,
    onError: (errors) => {
      toast.error('Could not create account', {
        description: Object.values(errors)[0] ?? 'Please check your details and try again.',
      })
    },
    onFinish: () => form.reset('password', 'password_confirmation'),
  })
}

onBeforeUnmount(() => {
  if (imageUrl.value) URL.revokeObjectURL(imageUrl.value)
})
</script>

<template>
  <Card>
    <CardHeader>
      <CardTitle>Create an account</CardTitle>
      <CardDescription>Enter your information below to create your Plenzy account</CardDescription>
    </CardHeader>
    <CardContent>
      <form class="grid gap-8 md:grid-cols-[11rem_minmax(0,1fr)]" @submit.prevent="submit">
        <div class="flex flex-col items-center justify-center gap-3 text-center">
          <label for="avatar" class="group relative cursor-pointer rounded-full focus-within:ring-2 focus-within:ring-ring focus-within:ring-offset-2">
            <input id="avatar" type="file" accept="image/*" class="sr-only" aria-describedby="avatar-help" @change="selectImage">
            <Avatar class="size-32">
              <AvatarImage v-if="imageUrl" :src="imageUrl" alt="Profile picture preview" />
              <AvatarFallback class="text-3xl">{{ initials }}</AvatarFallback>
            </Avatar>
            <span class="absolute inset-0 flex items-center justify-center rounded-full bg-black/60 text-xs font-medium text-white opacity-0 transition-opacity group-hover:opacity-100 group-focus-within:opacity-100" aria-hidden="true">Change</span>
            <span class="sr-only">Choose a profile picture</span>
          </label>
          <div><p class="text-sm font-medium">Profile picture </p><p id="avatar-help" class="mt-1 text-sm text-muted-foreground">Click the avatar to choose a photo.</p></div>
        </div>
        <FieldGroup>
          <div class="grid gap-4 sm:grid-cols-2">
            <Field>
              <FieldLabel for="first-name">First name</FieldLabel>
              <Input id="first-name" v-model="form.first_name" name="first_name" autocomplete="given-name" type="text" required />
            </Field>
            <Field>
              <FieldLabel for="last-name">Last name</FieldLabel>
              <Input id="last-name" v-model="form.last_name" name="last_name" autocomplete="family-name" type="text" required />
            </Field>
          </div>
          <Field>
            <FieldLabel for="email">Email</FieldLabel>
            <Input id="email" v-model="form.email" name="email" autocomplete="email" type="email" placeholder="mail@example.com" required />
            </Field>
          <div class="grid gap-4 sm:grid-cols-2">
            <Field>
              <FieldLabel for="password">Password</FieldLabel>
              <Input id="password" v-model="form.password" name="password" autocomplete="new-password" type="password" minlength="8" required />
              <FieldDescription>Must be at least 8 characters long.</FieldDescription>
            </Field>
            <Field>
              <FieldLabel for="confirm-password">Confirm password</FieldLabel>
              <Input id="confirm-password" v-model="form.password_confirmation" name="password_confirmation" autocomplete="new-password" type="password" required />
            </Field>
          </div>
          <Field>
            <Button type="submit" :disabled="form.processing">Create Account</Button>
            <FieldDescription class="text-center">Already have an account? <a href="/login">Sign in</a></FieldDescription>
          </Field>
        </FieldGroup>
      </form>
    </CardContent>
  </Card>
</template>



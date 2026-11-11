<script setup lang="ts">
import { useForm } from '@inertiajs/vue3'
import { toast } from 'vue-sonner'
import { Button } from '@/components/ui/button'
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from '@/components/ui/card'
import { Field, FieldDescription, FieldGroup, FieldLabel } from '@/components/ui/field'
import { Input } from '@/components/ui/input'
const form = useForm({ email: '', password: '' })

function submit() {
  form.post('/login', {
    onError: (errors) => {
      toast.error('Could not sign in', {
        description: Object.values(errors)[0] ?? 'Please check your email and password.',
      })
    },
    onFinish: () => form.reset('password'),
  })
}
</script>

<template>
  <Card>
    <CardHeader>
      <CardTitle>Sign in</CardTitle>
      <CardDescription>Enter your credentials to access your account.</CardDescription>
    </CardHeader>
    <CardContent>
      <form @submit.prevent="submit">
        <FieldGroup>
          <Field>
            <FieldLabel for="email">Email</FieldLabel>
            <Input id="email" v-model="form.email" name="email" autocomplete="email" type="email" placeholder="mail@example.com" required />
          </Field>
          <div>
            <Field>
              <FieldLabel for="password">Password</FieldLabel>
              <Input id="password" v-model="form.password" name="password" autocomplete="current-password" type="password" minlength="8" required />
            </Field>
          </div>
          <Field>
            <Button type="submit" :disabled="form.processing">Log in</Button>
            <FieldDescription class="text-center">Don't have an account? <a href="/register">Register</a></FieldDescription>
          </Field>
        </FieldGroup>
      </form>
    </CardContent>
  </Card>
</template>


<script setup lang="ts">
import { computed, onBeforeUnmount, onMounted, ref } from 'vue'
import { useForm } from '@inertiajs/vue3'
import { Check } from '@lucide/vue'
import { Avatar, AvatarFallback, AvatarImage } from '@/components/ui/avatar'
import { Button } from '@/components/ui/button'
import { Field, FieldLabel } from '@/components/ui/field'
import { Input } from '@/components/ui/input'

type User = { id: number; first_name: string; last_name: string; email: string; avatar: string | null }
const props = defineProps<{ teamId: number }>()
const query = ref('')
const results = ref<User[]>([])

const loading = ref(false)

const searchError = ref(false)
const form = useForm({ user_ids: [] as number[] })

let controller: AbortController | undefined
let requestId = 0

function initials(user: User) {
  return (user.first_name.trim().charAt(0) + user.last_name.trim().charAt(0)).toUpperCase() || '?'
}

const filteredUsers = computed(() => {
  const terms = query.value.trim().toLocaleLowerCase().split(/\s+/).filter(Boolean)
  if (!terms.length) return results.value

  return results.value
    .filter(user => {
      const text = `${user.first_name} ${user.last_name} ${user.email}`.toLocaleLowerCase()
      return terms.every(term => text.includes(term))
    })
    .slice()
    .sort((a, b) => {
      const score = (user: User) => {
        const fields = [user.first_name, user.last_name, user.email].map(field => field.toLocaleLowerCase())
        return terms.reduce((total, term) => total + (fields.some(field => field.startsWith(term)) ? 1 : 0), 0)
      }
      return score(b) - score(a) || a.first_name.localeCompare(b.first_name) || a.last_name.localeCompare(b.last_name)
    })
})

async function loadUsers() {
  controller?.abort()
  controller = new AbortController()
  const id = ++requestId
  loading.value = true
  searchError.value = false
  try {
    const response = await fetch(`/teams/${props.teamId}/member-search`, {
      headers: { Accept: 'application/json' }, signal: controller.signal,
    })
    if (!response.ok) throw new Error('Search failed')
    const users: User[] = await response.json()
    if (id === requestId) results.value = users
  } catch (error) {
    if (id === requestId && !(error instanceof DOMException && error.name === 'AbortError')) searchError.value = true
  } finally {
    if (id === requestId) loading.value = false
  }
}

onMounted(loadUsers)
function toggleUser(user: User) {
  form.user_ids = form.user_ids.includes(user.id)
    ? form.user_ids.filter(id => id !== user.id)
    : [...form.user_ids, user.id]
  form.clearErrors()
}

function submit() {
  form.post(`/teams/${props.teamId}/members/bulk`, {
    preserveScroll: true,
    onSuccess: () => { form.reset(); query.value = ''; loadUsers() },
  })
}
onBeforeUnmount(() => { requestId++; controller?.abort() })
</script>

<template>
  <form class="mt-4 max-w-md space-y-3" @submit.prevent="submit">
    <Field>
      <FieldLabel :for="`member-search-${teamId}`">Find people</FieldLabel>
      <Input :id="`member-search-${teamId}`" v-model="query" type="search" autocomplete="off" placeholder="Search name or email" />

      <p v-if="loading" class="text-sm text-muted-foreground" role="status">Searching…</p>
      <p v-else-if="searchError" class="text-sm text-destructive" role="alert">Could not search for users. Please try again.</p>
      <p v-else-if="!filteredUsers.length" class="text-sm text-muted-foreground" role="status">No matching users found.</p>
      <ul v-if="!loading && !searchError && filteredUsers.length" class="divide-y rounded-md border" aria-label="Matching users">
        <li v-for="user in filteredUsers" :key="user.id">
          <Button type="button" variant="ghost" class="h-auto w-full justify-start gap-3 rounded-none p-3 text-left" :aria-pressed="form.user_ids.includes(user.id)" @click="toggleUser(user)">
            <Avatar class="size-9 shrink-0"><AvatarImage v-if="user.avatar" :src="`/storage/${user.avatar}`" :alt="`${user.first_name} ${user.last_name}`" /><AvatarFallback>{{ initials(user) }}</AvatarFallback></Avatar>
            <span class="grid min-w-0"><span class="truncate font-medium">{{ user.first_name }} {{ user.last_name }}</span><span class="truncate text-xs font-normal text-muted-foreground">{{ user.email }}</span></span>
            <Check v-if="form.user_ids.includes(user.id)" class="ml-auto size-4 shrink-0" aria-hidden="true" />
          </Button>
        </li>
      </ul>
    </Field>
    <p class="text-sm text-muted-foreground" aria-live="polite">{{ form.user_ids.length }} selected</p>
    <p v-if="form.errors.user_ids || Object.keys(form.errors).some(key => key.startsWith('user_ids.'))" class="text-sm text-destructive" role="alert">{{ form.errors.user_ids || 'Some selected users are unavailable. Refresh and try again.' }}</p>
    <Button type="submit" :disabled="form.processing || !form.user_ids.length">Add members</Button>
  </form>
</template>



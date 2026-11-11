<script setup lang="ts">
import { usePage } from '@inertiajs/vue3'
import { CalendarDays, CheckSquare2, FolderKanban } from '@lucide/vue'
import { dashboard } from '@/routes'

defineOptions({
  layout: {
    breadcrumbs: [
      { title: 'Workspace', href: dashboard() },
      { title: 'Overview', href: dashboard() },
    ],
  },
})

const page = usePage<{ auth: { user: { first_name: string; last_name: string } | null } }>()

const sections = [
  { title: 'My tasks', description: 'No data', icon: CheckSquare2 },
  { title: 'Projects', description: 'No data', icon: FolderKanban },
  { title: 'Calendar', description: 'No data', icon: CalendarDays },
]

</script>

<template>
  <div class="flex flex-1 flex-col gap-6 p-4 md:p-6">
    <div>
      <h1 class="text-2xl font-semibold tracking-tight">Overview</h1>
      <p class="mt-1 text-sm text-muted-foreground"><template v-if="page.props.auth.user">Welcome, {{ page.props.auth.user.first_name }} {{ page.props.auth.user.last_name }}. </template><template v-else>Welcome to Plenzy. </template>Here you can keep track of your work.</p>
    </div>
    <div class="grid gap-4 md:grid-cols-3">
      <section v-for="section in sections" :key="section.title" class="flex min-h-32 flex-col rounded-xl border bg-card p-5 text-card-foreground">
        <div class="flex items-center justify-between gap-3">
          <h2 class="text-sm font-medium">{{ section.title }}</h2>
          <component :is="section.icon" class="size-4 text-muted-foreground" />
        </div>
        <p class="mt-4 text-sm text-muted-foreground">{{ section.description }}</p>
      </section>
    </div>
    <section class="flex min-h-72 flex-1 flex-col rounded-xl border bg-card p-5 text-card-foreground">
      <h2 class="font-semibold">Team activity</h2>
      <!-- <p class="mt-1 text-sm text-muted-foreground">An overview of your work and team activity will appear here.</p> -->
      <div class="flex flex-1 items-center justify-center py-12 text-center text-sm text-muted-foreground">
        No data
      </div>
    </section>
  </div>
</template>

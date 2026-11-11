<script setup lang="ts">
import { Head, Link, usePage } from '@inertiajs/vue3'
import { ArrowRight, CheckSquare2, FolderKanban, Layers3, UsersRound } from '@lucide/vue'
import { Button } from '@/components/ui/button'
import { Card, CardDescription, CardHeader, CardTitle } from '@/components/ui/card'

const page = usePage<{ auth: { user: unknown | null } }>()

const features = [
  { icon: CheckSquare2, title: 'Tasks that stay visible', description: 'Keep the next piece of work clear, without losing the bigger picture.' },
  { icon: FolderKanban, title: 'Projects in one place', description: 'Group related work so everyone understands what the team is working toward.' },
  { icon: UsersRound, title: 'A shared team view', description: 'Give people a simple place to see the work they are part of.' },
]
</script>

<template>
  <Head title="Plenzy" />

  <div class="min-h-screen bg-background text-foreground">
    <header class="border-b">
      <nav class="mx-auto flex h-16 max-w-6xl items-center justify-between px-5 sm:px-6" aria-label="Main navigation">
        <Link href="/" class="flex items-center gap-2 font-semibold tracking-tight">
          <span class="flex size-8 items-center justify-center rounded-md bg-primary text-primary-foreground"><Layers3 class="size-4" /></span>
          Plenzy
        </Link>
        <div class="flex items-center gap-2">
          <template v-if="!page.props.auth.user">
            <Button as-child variant="ghost" size="sm"><Link href="/login">Sign in</Link></Button>
            <Button as-child size="sm"><Link href="/register">Create account</Link></Button>
          </template>
          <Button v-else as-child size="sm"><Link href="/dashboard">Open workspace</Link></Button>
        </div>
      </nav>
    </header>

    <main>
      <section class="mx-auto flex min-h-[calc(100dvh-4rem)] max-w-6xl items-center px-6 py-20 lg:px-8">
        <div class="mx-auto max-w-3xl text-center">
          <h1 class="mt-4 text-6xl font-semibold leading-[1.04] tracking-tight sm:text-7xl lg:text-8xl">Keep work <span class="text-muted-foreground">on track.</span></h1>
          <p class="mx-auto mt-6 max-w-2xl text-lg leading-8 text-muted-foreground">Plenzy keeps tasks, projects and the people involved together, so the next step is clear without adding more process.</p>
          <div class="mt-8 flex flex-wrap justify-center gap-3">
            <Button as-child size="lg"><Link :href="page.props.auth.user ? '/dashboard' : '/register'">{{ page.props.auth.user ? 'Open workspace' : 'Get started' }} <ArrowRight /></Link></Button>
            <Button as-child size="lg" variant="outline"><a href="#how-it-works">See how it works</a></Button>
          </div>
        </div>
      </section>

      <section id="how-it-works" class="border-y bg-muted/30">
        <div class="mx-auto max-w-6xl px-5 py-16 sm:px-6 sm:py-20">
          <div class="max-w-2xl"><h2 class="text-2xl font-semibold tracking-tight sm:text-3xl">Everything your team needs to stay aligned.</h2><p class="mt-3 leading-7 text-muted-foreground">Keep work organised, visible and easy to discuss.</p></div>
          <div class="mt-10 grid gap-4 md:grid-cols-3">
            <Card v-for="feature in features" :key="feature.title" class="shadow-none">
              <CardHeader>
                <div class="flex size-9 items-center justify-center rounded-md bg-muted"><component :is="feature.icon" class="size-4" /></div>
                <CardTitle class="mt-4 text-base">{{ feature.title }}</CardTitle>
                <CardDescription class="leading-6">{{ feature.description }}</CardDescription>
              </CardHeader>
            </Card>
          </div>
        </div>
      </section>

      <section class="mx-auto flex max-w-6xl flex-col gap-6 px-5 py-16 sm:flex-row sm:items-center sm:justify-between sm:px-6 sm:py-20">
        <div><h2 class="text-2xl font-semibold tracking-tight">Ready to organise the next step?</h2><p class="mt-2 text-muted-foreground">Create your new account now.</p></div>
        <Button as-child size="lg"><Link :href="page.props.auth.user ? '/dashboard' : '/register'">{{ page.props.auth.user ? 'Open workspace' : 'Create account' }} <ArrowRight class="size-4" /></Link></Button>
      </section>
    </main>

    <footer class="border-t"><div class="mx-auto flex h-16 max-w-6xl items-center justify-between px-5 text-sm text-muted-foreground sm:px-6"><span class="font-medium text-foreground">Plenzy</span><span>Simple planning for teams.</span></div></footer>
  </div>
</template>

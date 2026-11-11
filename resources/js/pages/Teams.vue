<script setup lang="ts">
import { computed, onBeforeUnmount, ref } from 'vue'
import { router, useForm } from '@inertiajs/vue3'
import { toast } from 'vue-sonner'
import 'vue-sonner/style.css'
import { ChevronDown, Pencil, Plus, Trash2, UsersRound } from '@lucide/vue'
import AppSidebar from '@/components/AppSidebar.vue'
import TeamMemberPicker from '@/components/TeamMemberPicker.vue'
import { Avatar, AvatarFallback, AvatarImage } from '@/components/ui/avatar'
import { Button } from '@/components/ui/button'
import { Card, CardContent } from '@/components/ui/card'
import { Field, FieldLabel } from '@/components/ui/field'
import { Input } from '@/components/ui/input'
import { Textarea } from '@/components/ui/textarea'
import { Dialog, DialogContent, DialogDescription, DialogFooter, DialogHeader, DialogTitle } from '@/components/ui/dialog'
import { AlertDialog, AlertDialogAction, AlertDialogCancel, AlertDialogContent, AlertDialogDescription, AlertDialogFooter, AlertDialogHeader, AlertDialogTitle, AlertDialogTrigger } from '@/components/ui/alert-dialog'
import { SidebarInset, SidebarProvider, SidebarTrigger } from '@/components/ui/sidebar'
import { Toaster } from '@/components/ui/sonner'

type Member = { id: number; first_name: string; last_name: string; email: string; avatar: string | null; pivot: { role: string } }
type Team = { id: number; name: string; description: string | null; icon: string | null; pivot: { role: string }; members: Member[] }
defineProps<{ teams: Team[] }>()

const panelOpen = ref(false)
const editing = ref<number | null>(null)
const expanded = ref<number | null>(null)
const form = useForm({ name: '', description: '', icon: null as File | null, remove_icon: false })
const currentIcon = ref<string | null>(null)
const preview = ref('')
const iconUrl = computed(() => preview.value || (!form.remove_icon && currentIcon.value ? '/storage/' + currentIcon.value : ''))

function initials(name: string) {
  return name.trim().split(/\s+/).filter(Boolean).slice(0, 2).map(part => part.charAt(0)).join('').toUpperCase() || '?'
}

function resetForm() {
  if (preview.value) URL.revokeObjectURL(preview.value)
  preview.value = ''
  currentIcon.value = null
  editing.value = null
  form.reset()
  form.clearErrors()
}

function createTeam() {
  resetForm()
  panelOpen.value = true
}

function edit(team: Team) {
  resetForm()
  editing.value = team.id
  form.name = team.name
  form.description = team.description ?? ''
  currentIcon.value = team.icon
  panelOpen.value = true
}

function selectIcon(event: Event) {
  const file = (event.target as HTMLInputElement).files?.[0] || null
  if (preview.value) URL.revokeObjectURL(preview.value)
  form.icon = file
  form.remove_icon = false
  preview.value = file && file.type.startsWith('image/') ? URL.createObjectURL(file) : ''
}

function removeIcon() {
  if (preview.value) URL.revokeObjectURL(preview.value)
  preview.value = ''
  form.icon = null
  form.remove_icon = true
}

function submit() {
  const isEditing = editing.value !== null
  const teamName = form.name
  const options = {
    preserveScroll: true,
    forceFormData: true,
    onSuccess: () => {
      toast.success(isEditing ? 'Team updated' : 'Team created', {
        description: isEditing
          ? 'Your changes were saved.'
          : `${teamName} was created.`,
      })
      panelOpen.value = false
      resetForm()
    },
    onError: (errors) => {
      toast.error('Could not save team', {
        description: errors.name ?? 'Please check the form and try again.',
      })
    },
  }

  if (editing.value !== null) {
    form.transform(data => ({ ...data, _method: 'put' })).post(`/teams/${editing.value}`, options)
  } else {
    form.transform(data => data).post('/teams', options)
  }
}

onBeforeUnmount(() => { if (preview.value) URL.revokeObjectURL(preview.value) })

function remove(team: Team) {
  router.delete(`/teams/${team.id}`, {
    preserveScroll: true,
    onSuccess: () => {
      if (expanded.value === team.id) {
        expanded.value = null
      }

      toast.success('Team deleted', {
        description: `${team.name} was successfully deleted.`,
      })
    },
    onError: () => {
      toast.error('Could not delete team', {
        description: 'Please try again.',
      })
    },
  })
}

function toggleMembers(team: Team) {
  expanded.value = expanded.value === team.id ? null : team.id
}

function removeMember(team: Team, member: Member) {
  router.delete(`/teams/${team.id}/members/${member.id}`, { 
    preserveScroll: true 
  })
}
</script>

<template>
  <SidebarProvider>
    <AppSidebar />
    <SidebarInset>
      <header class="flex h-16 items-center gap-3 border-b px-4 md:px-6">
        <SidebarTrigger class="-ml-1" /><span class="text-sm text-muted-foreground">Workspace /</span><span class="text-sm font-medium">Teams</span>
      </header>
      <main class="w-full flex-1 space-y-6 p-4 md:p-6">
        <div class="flex flex-wrap items-start justify-between gap-4">
          <div><h1 class="text-2xl font-semibold tracking-tight">Teams</h1><p class="mt-1 text-sm text-muted-foreground">Manage your teams and the people you work with.</p></div>
          <Button @click="createTeam"><Plus class="size-4" /> New team</Button>
        </div>

        <Card v-if="!teams.length">
          <CardContent class="flex flex-col items-center gap-3 py-12 text-center">
            <div class="flex size-12 items-center justify-center rounded-full bg-muted"><UsersRound class="size-5 text-muted-foreground" /></div>
            <div><h2 class="font-semibold">No teams yet</h2><p class="mt-1 text-sm text-muted-foreground">Create a team to start working together.</p></div>
            <Button variant="outline" @click="createTeam"><Plus class="size-4" /> Create team</Button>
          </CardContent>
        </Card>

        <div v-else class="space-y-3">
          <p class="text-sm font-medium text-muted-foreground">Your teams · {{ teams.length }}</p>
          <Card v-for="team in teams" :key="team.id" class="py-0" >
            <CardContent class="p-0">
              <div class="relative flex flex-wrap items-center gap-4 p-4 sm:p-5 cursor-pointer transition-colors hover:bg-muted/20" @click="toggleMembers(team)">
                <Avatar class="size-12 rounded-xl"><AvatarImage v-if="team.icon" :src="`/storage/${team.icon}`" :alt="team.name" /><AvatarFallback class="rounded-xl text-sm font-semibold">{{ initials(team.name) }}</AvatarFallback></Avatar>
                <div class="min-w-0 flex-1">
                  <h2 class="truncate font-semibold">{{ team.name }}</h2>
                  <p class="mt-1 text-sm text-muted-foreground">{{ team.members.length }} {{ team.members.length === 1 ? 'member' : 'members' }} · <span class="capitalize">{{ team.pivot.role }}</span></p>
                  <p v-if="team.description" class="mt-1 whitespace-pre-wrap text-sm text-muted-foreground">{{ team.description }}</p>
                </div>
                <div class="flex -space-x-2 md:absolute md:left-1/2 md:-translate-x-1/2" :aria-label="`${team.members.length} team members`">
                  <Avatar
                    v-for="member in team.members.slice(0, 3)"
                    :key="member.id"
                    class="size-8 border-2 border-card"
                    :title="`${member.first_name} ${member.last_name}`"
                  >
                    <AvatarImage v-if="member.avatar" :src="`/storage/${member.avatar}`" :alt="`${member.first_name} ${member.last_name}`" />
                    <AvatarFallback class="text-[10px]">{{ initials(`${member.first_name} ${member.last_name}`) }}</AvatarFallback>
                  </Avatar>
                  <Avatar v-if="team.members.length > 3" class="size-8 border-2 border-card">
                    <AvatarFallback class="bg-muted text-[10px] font-medium text-muted-foreground">+{{ team.members.length - 3 }}</AvatarFallback>
                  </Avatar>
                </div>
                <div class="flex flex-wrap items-center gap-1" @click.stop>
                  <!-- <Button variant="outline" size="sm" :aria-expanded="expanded === team.id" :aria-controls="`team-members-${team.id}`" @click="toggleMembers(team)">Members <ChevronDown class="size-4 transition-transform" :class="{ 'rotate-180': expanded === team.id }" /></Button> -->
                  <template v-if="team.pivot.role === 'owner'">
                    <Button variant="ghost" size="icon-sm" :aria-label="`Edit ${team.name}`" @click="edit(team)"><Pencil class="size-4" /></Button>
                    <AlertDialog>
                      <AlertDialogTrigger as-child>
                        <Button variant="ghost" size="icon-sm" :aria-label="`Delete ${team.name}`">
                          <Trash2 class="size-4" /></Button>
                        </AlertDialogTrigger>
                        <AlertDialogContent>
                          <AlertDialogHeader>
                            <AlertDialogTitle>Delete {{ team.name }}?</AlertDialogTitle>
                            <AlertDialogDescription>This team and all its projects and tasks will be deleted.</AlertDialogDescription>
                          </AlertDialogHeader>
                          <AlertDialogFooter>
                            <AlertDialogCancel>Cancel</AlertDialogCancel>
                            <AlertDialogAction @click="remove(team)">Delete team</AlertDialogAction>
                          </AlertDialogFooter>
                        </AlertDialogContent>
                      </AlertDialog>
                  </template>
                </div>
              </div>
              <div v-if="expanded === team.id" :id="`team-members-${team.id}`" class="border-t p-4 sm:p-5">
                <h3 class="text-sm font-semibold">Members</h3>
                <ul class="mt-3 divide-y text-sm">
                  <li v-for="member in team.members" :key="member.id" class="flex items-center gap-3 py-3">
                    <Avatar class="size-9"><AvatarImage v-if="member.avatar" :src="`/storage/${member.avatar}`" :alt="`${member.first_name} ${member.last_name}`" /><AvatarFallback class="text-xs">{{ initials(`${member.first_name} ${member.last_name}`) }}</AvatarFallback></Avatar>
                    <div class="min-w-0 flex-1"><p class="truncate font-medium">{{ member.first_name }} {{ member.last_name }} <span class="font-normal text-muted-foreground">· {{ member.pivot.role }}</span></p><p class="truncate text-xs text-muted-foreground">{{ member.email }}</p></div>
                    <AlertDialog v-if="team.pivot.role === 'owner' && member.pivot.role !== 'owner'"><AlertDialogTrigger as-child><Button variant="outline" size="sm">Remove</Button></AlertDialogTrigger><AlertDialogContent><AlertDialogHeader><AlertDialogTitle>Remove {{ member.first_name }} {{ member.last_name }}?</AlertDialogTitle><AlertDialogDescription>This user will be removed from {{ team.name }}.</AlertDialogDescription></AlertDialogHeader><AlertDialogFooter><AlertDialogCancel>Cancel</AlertDialogCancel><AlertDialogAction @click="removeMember(team, member)">Remove member</AlertDialogAction></AlertDialogFooter></AlertDialogContent></AlertDialog>
                  </li>
                </ul>
                <TeamMemberPicker v-if="team.pivot.role === 'owner'" :team-id="team.id" />
              </div>
            </CardContent>
          </Card>
        </div>
      </main>
      <Toaster position="bottom-right" />
      <Dialog v-model:open="panelOpen">
        <DialogContent class="sm:max-w-md">
          <DialogHeader><DialogTitle>{{ editing === null ? 'Create team' : 'Edit team' }}</DialogTitle><DialogDescription>{{ editing === null ? 'Create a new team.' : 'Update your team details.' }}</DialogDescription></DialogHeader>
          <form class="grid gap-5" @submit.prevent="submit">
            <Field>
              <FieldLabel for="team-icon">Team icon (optional)</FieldLabel>
              <div class="flex items-center gap-4">
                <label for="team-icon" class="relative cursor-pointer rounded-xl focus-within:ring-2 focus-within:ring-ring focus-within:ring-offset-2">
                  <input id="team-icon" type="file" accept="image/*" class="sr-only" @change="selectIcon">
                  <Avatar class="size-16 rounded-xl"><AvatarImage v-if="iconUrl" :src="iconUrl" alt="Team icon preview" /><AvatarFallback class="rounded-xl text-lg">{{ initials(form.name) }}</AvatarFallback></Avatar>
                  <span class="sr-only">Choose team icon</span>
                </label>
                <div class="space-y-1"><p class="text-sm text-muted-foreground">Click the icon to choose an image (max 2 MB).</p><Button v-if="iconUrl" type="button" variant="outline" size="sm" @click="removeIcon">Remove icon</Button></div>
              </div>
              <p v-if="form.errors.icon" class="text-sm text-destructive">{{ form.errors.icon }}</p>
            </Field>
            <Field><FieldLabel for="team-name">Team name</FieldLabel><Input id="team-name" v-model="form.name" maxlength="255" required /></Field>
            <Field><FieldLabel for="team-description">Description <span class="text-muted-foreground">(optional)</span></FieldLabel><Textarea id="team-description" v-model="form.description" rows="4" /><p v-if="form.errors.description" class="text-sm text-destructive">{{ form.errors.description }}</p></Field>
            <DialogFooter><Button type="submit" :disabled="form.processing">{{ editing === null ? 'Create team' : 'Save changes' }}</Button><Button type="button" variant="outline" @click="panelOpen = false">Cancel</Button></DialogFooter>
          </form>
        </DialogContent>
      </Dialog>
    </SidebarInset>
  </SidebarProvider>
</template>

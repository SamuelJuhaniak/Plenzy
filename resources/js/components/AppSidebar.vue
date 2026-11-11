<script setup lang="ts">
import { computed } from 'vue'
import { router, usePage } from '@inertiajs/vue3'
import { DropdownMenuContent, DropdownMenuItem, DropdownMenuLabel, DropdownMenuPortal, DropdownMenuRoot, DropdownMenuSeparator, DropdownMenuTrigger } from 'reka-ui'
import { CalendarDays, CheckSquare2, ChevronsUpDown, FolderKanban, LayoutDashboard, Layers3, LogIn, LogOut, Settings, UsersRound } from '@lucide/vue'
import { Avatar, AvatarFallback, AvatarImage } from '@/components/ui/avatar'
import { Sidebar, SidebarContent, SidebarFooter, SidebarGroup, SidebarGroupContent, SidebarGroupLabel, SidebarHeader, SidebarMenu, SidebarMenuButton, SidebarMenuItem, SidebarRail } from '@/components/ui/sidebar'

const page = usePage<{ auth: { user: { first_name: string; last_name: string; email: string; avatar: string | null } | null } }>()
const user = computed(() => page.props.auth?.user)
const fullName = computed(() => user.value ? `${user.value.first_name} ${user.value.last_name}` : 'Guest')
const initials = computed(() => user.value ? (user.value.first_name.trim().charAt(0) + user.value.last_name.trim().charAt(0)).toUpperCase() : '?')

const planned = [
  { title: 'Projects', icon: FolderKanban },
  { title: 'My tasks', icon: CheckSquare2 },
  { title: 'Calendar', icon: CalendarDays },
]
</script>

<template>
  <Sidebar collapsible="icon" variant="inset">
    <SidebarHeader>
      <SidebarMenu>
        <SidebarMenuItem>
          <SidebarMenuButton size="lg" as-child>
            <a href="/dashboard">
              <div class="flex aspect-square size-8 items-center justify-center rounded-lg bg-sidebar-primary text-sidebar-primary-foreground">
                <Layers3 class="size-4" />
              </div>
              <div class="grid flex-1 text-left text-sm leading-tight">
                <span class="truncate font-semibold">Plenzy</span>
                <span class="truncate text-xs text-muted-foreground">My workspace</span>
              </div>
            </a>
          </SidebarMenuButton>
        </SidebarMenuItem>
      </SidebarMenu>
    </SidebarHeader>
    <SidebarContent>
      <SidebarGroup>
        <SidebarGroupLabel>Workspace</SidebarGroupLabel>
        <SidebarGroupContent>
          <SidebarMenu>
            <SidebarMenuItem>
              <SidebarMenuButton as-child :is-active="page.url.startsWith('/dashboard')" tooltip="Overview">
                <a href="/dashboard"><LayoutDashboard /><span>Overview</span></a>
              </SidebarMenuButton>
            </SidebarMenuItem>
            <!--<SidebarMenuItem>
              <SidebarMenuButton as-child :is-active="page.url.startsWith('/projects')" tooltip="Projects">
                <a href="/projects"><FolderKanban /><span>Projects</span></a>
              </SidebarMenuButton>
            </SidebarMenuItem> -->
            <SidebarMenuItem>
              <SidebarMenuButton as-child :is-active="page.url.startsWith('/teams')" tooltip="Teams">
                <a href="/teams"><UsersRound /><span>Teams</span></a>
              </SidebarMenuButton>
            </SidebarMenuItem>
            <SidebarMenuItem v-for="item in planned" :key="item.title">
              <SidebarMenuButton disabled :tooltip="`${item.title} — coming soon`">
                <component :is="item.icon" /><span>{{ item.title }}</span>
                <!-- <span class="ml-auto text-xs text-muted-foreground">Soon</span>-->
              </SidebarMenuButton>
            </SidebarMenuItem>
          </SidebarMenu>
        </SidebarGroupContent>
      </SidebarGroup>
    </SidebarContent>
    <SidebarFooter>
      <SidebarMenu>
        <SidebarMenuItem>
          <DropdownMenuRoot>
            <DropdownMenuTrigger as-child>
              <SidebarMenuButton size="lg" class="data-[state=open]:bg-sidebar-accent data-[state=open]:text-sidebar-accent-foreground">
                <Avatar class="size-8 shrink-0 rounded-lg">
                  <AvatarImage v-if="user?.avatar" :src="`/storage/${user.avatar}`" :alt="fullName" />
                  <AvatarFallback class="rounded-lg text-xs font-medium">{{ initials }}</AvatarFallback>
                </Avatar>
                <span class="grid flex-1 text-left text-sm leading-tight">
                  <span class="truncate font-semibold">{{ fullName }}</span>
                  <span class="truncate text-xs text-muted-foreground">{{ user?.email || 'Not signed in' }}</span>
                </span>
                <ChevronsUpDown class="ml-auto size-4" />
              </SidebarMenuButton>
            </DropdownMenuTrigger>
            <DropdownMenuPortal>
              <DropdownMenuContent side="top" align="end" :side-offset="8" class="z-50 min-w-56 rounded-lg border bg-popover p-1 text-popover-foreground shadow-md">
                <DropdownMenuLabel class="px-2 py-1.5 text-sm font-medium">
                  <span class="block truncate">{{ fullName }}</span>
                  <span class="block truncate text-xs font-normal text-muted-foreground">{{ user?.email || 'Not signed in' }}</span>
                </DropdownMenuLabel>
                <DropdownMenuSeparator class="-mx-1 my-1 h-px bg-border" />
                <DropdownMenuItem v-if="user" as-child>
                  <a href="/settings" class="flex items-center gap-2 rounded-sm px-2 py-1.5 text-sm outline-none focus:bg-accent focus:text-accent-foreground">
                    <Settings class="size-4" /> Settings
                  </a>
                </DropdownMenuItem>
                <DropdownMenuItem v-if="user" class="flex cursor-pointer items-center gap-2 rounded-sm px-2 py-1.5 text-sm outline-none focus:bg-accent focus:text-accent-foreground" @select="router.post('/logout')">
                  <LogOut class="size-4" /> Sign out
                </DropdownMenuItem>
                <DropdownMenuItem v-if="!user" as-child>
                  <a href="/login" class="flex items-center gap-2 rounded-sm px-2 py-1.5 text-sm outline-none focus:bg-accent focus:text-accent-foreground">
                    <LogIn class="size-4" /> Sign in
                  </a>
                </DropdownMenuItem>
              </DropdownMenuContent>
            </DropdownMenuPortal>
          </DropdownMenuRoot>
        </SidebarMenuItem>
      </SidebarMenu>
    </SidebarFooter>
    <SidebarRail />
  </Sidebar>
</template>



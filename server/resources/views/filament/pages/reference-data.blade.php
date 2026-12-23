<x-filament-panels::page>
    <div class="grid grid-cols-1 gap-6 md:grid-cols-3">
        <div class="rounded-xl border border-gray-200 bg-white p-5 shadow-sm dark:border-white/10 dark:bg-gray-900">
            <h3 class="mb-3 text-base font-semibold">قدرات الأنشطة التجارية</h3>
            <ul class="divide-y divide-gray-100 dark:divide-white/10">
                @forelse ($capabilities as $item)
                    <li class="flex items-center justify-between py-2 text-sm">
                        <span class="font-mono">{{ $item->code }}</span>
                        <span class="{{ $item->retired_at ? 'text-danger-600' : 'text-success-600' }}">
                            {{ $item->retired_at ? 'متوقفة' : 'نشطة' }}
                        </span>
                    </li>
                @empty
                    <li class="py-2 text-sm text-gray-500">لا توجد بيانات</li>
                @endforelse
            </ul>
        </div>

        <div class="rounded-xl border border-gray-200 bg-white p-5 shadow-sm dark:border-white/10 dark:bg-gray-900">
            <h3 class="mb-3 text-base font-semibold">الأدوار التجارية (للأنشطة فقط)</h3>
            <ul class="divide-y divide-gray-100 dark:divide-white/10">
                @forelse ($roles as $item)
                    <li class="flex items-center justify-between py-2 text-sm">
                        <span class="font-mono">{{ $item->code }}</span>
                        <span class="{{ $item->is_active ? 'text-success-600' : 'text-danger-600' }}">
                            {{ $item->is_active ? 'نشط' : 'معطل' }}
                        </span>
                    </li>
                @empty
                    <li class="py-2 text-sm text-gray-500">لا توجد بيانات</li>
                @endforelse
            </ul>
        </div>

        <div class="rounded-xl border border-gray-200 bg-white p-5 shadow-sm dark:border-white/10 dark:bg-gray-900">
            <h3 class="mb-3 text-base font-semibold">أنواع الاعتماد والتوثيق</h3>
            <ul class="divide-y divide-gray-100 dark:divide-white/10">
                @forelse ($verificationTypes as $item)
                    <li class="flex items-center justify-between py-2 text-sm">
                        <div>
                            <span class="font-mono">{{ $item->code }}</span>
                            <span class="ms-2 text-xs text-gray-500">({{ $item->subject_kind }})</span>
                        </div>
                        <span class="{{ $item->retired_at ? 'text-danger-600' : 'text-success-600' }}">
                            {{ $item->retired_at ? 'متوقف' : 'نشط' }}
                        </span>
                    </li>
                @empty
                    <li class="py-2 text-sm text-gray-500">لا توجد بيانات</li>
                @endforelse
            </ul>
        </div>
    </div>
</x-filament-panels::page>

export function LoadingGrid({ count = 6 }) {
  return (
    <div className="grid grid-cols-1 gap-x-8 gap-y-10 sm:grid-cols-2 lg:grid-cols-3">
      {Array.from({ length: count }).map((_, idx) => (
        <div key={idx} className="animate-pulse">
          <div className="aspect-[515/290] w-full rounded-xl bg-[#ebebeb] dark:bg-[#272a30]" />
          <div className="mt-3.5 flex items-center justify-between gap-3">
            <div className="flex items-center gap-3.5">
              <div className="h-10 w-10 rounded-full bg-[#ebebeb] dark:bg-[#272a30]" />
              <div className="space-y-2">
                <div className="h-4 w-36 rounded bg-[#ebebeb] dark:bg-[#272a30]" />
                <div className="h-3 w-24 rounded bg-[#ebebeb] dark:bg-[#272a30]" />
              </div>
            </div>
            <div className="h-5 w-12 rounded bg-[#ebebeb] dark:bg-[#272a30]" />
          </div>
        </div>
      ))}
    </div>
  );
}

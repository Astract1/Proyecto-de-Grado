export default function Home() {
  return (
    <main className="flex min-h-screen flex-col items-center justify-center p-24">
      <div className="z-10 max-w-5xl w-full items-center justify-between font-mono text-sm lg:flex">
        <div className="fixed bottom-0 left-0 flex h-48 w-full items-end justify-center bg-gradient-to-t from-white via-white dark:from-black dark:via-black lg:static lg:h-auto lg:w-auto lg:bg-none">
          <h1 className="text-4xl font-bold">
            Proyecto de Grado 🎓 - HOT RELOAD WORKS! 🔥
          </h1>
        </div>
      </div>

      <div className="relative flex place-items-center before:absolute before:h-[300px] before:w-[480px] before:-translate-x-1/2 before:rounded-full before:bg-gradient-radial before:from-white before:to-transparent before:blur-2xl before:content-[''] after:absolute after:-z-20 after:h-[180px] after:w-[240px] after:translate-x-1/3 after:bg-gradient-conic after:from-sky-200 after:via-blue-200 after:blur-2xl after:content-[''] before:dark:bg-gradient-to-br before:dark:from-transparent before:dark:to-blue-700 before:dark:opacity-10 after:dark:from-sky-900 after:dark:via-[#0141ff] after:dark:opacity-40 before:lg:h-[360px] z-[-1]">
        <div className="text-center">
          <h2 className="mb-4 text-2xl font-semibold">
            Desarrollo Full Stack 🚀
          </h2>
          <p className="text-lg opacity-75 mb-8">
            Next.js + Node.js + TypeScript + PostgreSQL
          </p>
          
          <div className="grid grid-cols-2 gap-4 max-w-lg mx-auto">
            <div className="p-4 bg-white/10 backdrop-blur rounded-lg border border-gray-200 dark:border-gray-800">
              <h3 className="font-bold text-green-600 dark:text-green-400">✅ Frontend</h3>
              <p className="text-sm opacity-75">Next.js 14 + React 18</p>
            </div>
            <div className="p-4 bg-white/10 backdrop-blur rounded-lg border border-gray-200 dark:border-gray-800">
              <h3 className="font-bold text-green-600 dark:text-green-400">✅ Backend</h3>
              <p className="text-sm opacity-75">Node.js + Express</p>
            </div>
            <div className="p-4 bg-white/10 backdrop-blur rounded-lg border border-gray-200 dark:border-gray-800">
              <h3 className="font-bold text-green-600 dark:text-green-400">✅ Database</h3>
              <p className="text-sm opacity-75">PostgreSQL 15</p>
            </div>
            <div className="p-4 bg-white/10 backdrop-blur rounded-lg border border-gray-200 dark:border-gray-800">
              <h3 className="font-bold text-orange-600 dark:text-orange-400">🔥 Hot Reload</h3>
              <p className="text-sm opacity-75">Nodemon + Next.js</p>
            </div>
          </div>

          <div className="mt-8 space-x-4">
            <a 
              href="http://localhost:3001/health" 
              target="_blank" 
              rel="noopener noreferrer"
              className="inline-block px-6 py-3 bg-blue-600 hover:bg-blue-700 text-white rounded-lg font-medium transition-colors"
            >
              Test Backend API
            </a>
            <a 
              href="http://localhost:5051" 
              target="_blank" 
              rel="noopener noreferrer"
              className="inline-block px-6 py-3 bg-green-600 hover:bg-green-700 text-white rounded-lg font-medium transition-colors"
            >
              Open pgAdmin
            </a>
          </div>
        </div>
      </div>
    </main>
  );
}
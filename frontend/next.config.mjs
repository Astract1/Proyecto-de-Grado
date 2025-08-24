/** @type {import('next').NextConfig} */
const nextConfig = {
  // Enable hot reload and fast refresh
  reactStrictMode: true,
  swcMinify: true,
  
  // Hot reload configuration for Docker/Windows
  webpack: (config, { dev, isServer }) => {
    if (dev && !isServer) {
      // Enable hot module replacement with polling for Docker
      config.watchOptions = {
        poll: 1000,
        aggregateTimeout: 300,
        ignored: ['node_modules', '.next'],
      };
    }
    return config;
  },
  
  images: {
    domains: ['localhost'],
  },
  
  env: {
    BACKEND_URL: process.env.BACKEND_URL || 'http://localhost:3001',
  },
};

export default nextConfig;
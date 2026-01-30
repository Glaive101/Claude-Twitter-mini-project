// Playwright configuration for WSL2/root environment
module.exports = {
  use: {
    launchOptions: {
      args: ['--no-sandbox', '--disable-setuid-sandbox']
    }
  },
  webServer: {
    command: 'bin/rails server -p 3000',
    port: 3000,
    reuseExistingServer: true,
  }
};

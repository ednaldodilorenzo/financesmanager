const { defineConfig } = require("@vue/cli-service");
const packageJson = require("./package.json");

// Vue CLI exposes every VUE_APP_* variable to the client; fall back to package.json
process.env.VUE_APP_VERSION = process.env.VUE_APP_VERSION || packageJson.version;

module.exports = defineConfig({
  transpileDependencies: true,
});

module.exports = {
  devServer: {
    proxy: "http://app:8080",
    // Permite o acesso pelo nome do serviço na rede do docker compose
    // (ex.: Cypress no serviço e2e usando http://client:8080).
    allowedHosts: ["client"],
  },
  configureWebpack: {
    devtool: "source-map",
  },
};

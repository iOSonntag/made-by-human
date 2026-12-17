/// <reference path="./.sst/platform/config.d.ts" />

// SST v4 requires export default $config(); named re-export is not supported by the framework
export default $config(
{
  app(input)
  {
    void input;
    return {
      name: "byhuman",
      removal: "retain",
      home: "aws",
      providers: {
        aws: { profile: "galaxfinity" },
      },
    };
  },
  async run()
  {
    new sst.aws.StaticSite("Web",
    {
      build: {
        command: "npm run build",
        output: "dist",
      },
      environment: {
        PUBLIC_SITE_URL: process.env.PUBLIC_SITE_URL ?? "example.com",
      },
    });
  },
});

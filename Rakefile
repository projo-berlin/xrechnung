require "pathname"
require "bundler/gem_tasks"
require "rake/testtask"

Rake::TestTask.new(:test) do |t|
  t.libs << "test"
  t.pattern = "test/**/*_test.rb"
  t.warning = false
end

task :default => :test

namespace :validator do
  # Versioned paths, so that changing a release here downloads it instead of reusing the old files.
  VALIDATOR_DIR     = Pathname.new(__dir__).join("validator")
  VALIDATOR_JAR_URL = "https://github.com/itplr-kosit/validator/releases/download/v1.6.3/validator-1.6.3-standalone.jar"
  SCENARIOS_ZIP_URL = "https://github.com/itplr-kosit/validator-configuration-xrechnung/releases/download/v2026-08-31/xrechnung-3.0.2-validator-configuration-2026-08-31.zip"

  validator_jar = VALIDATOR_DIR.join(File.basename(VALIDATOR_JAR_URL))
  scenarios_zip = VALIDATOR_DIR.join(File.basename(SCENARIOS_ZIP_URL))
  scenarios_dir = scenarios_zip.sub_ext("")
  scenarios     = scenarios_dir.join("scenarios.xml")

  { validator_jar => VALIDATOR_JAR_URL, scenarios_zip => SCENARIOS_ZIP_URL }.each do |path, url|
    file path.to_s do
      require "httparty"

      res = HTTParty.get(url, follow_redirects: true)
      raise "Downloading #{url} failed with status #{res.code}" unless res.success?

      VALIDATOR_DIR.mkpath
      path.binwrite(res.body)
    end
  end

  file scenarios.to_s => scenarios_zip.to_s do
    require "zip"

    Zip::File.foreach(scenarios_zip.to_s) do |entry|
      target = scenarios_dir.join(entry.name)
      target.dirname.mkpath
      entry.extract(target.to_s) { true }
    end
    touch scenarios.to_s
  end

  desc "Download official validator and scenarios"
  task download: [validator_jar.to_s, scenarios.to_s]

  desc "Run validator on test fixtures"
  task run: :download do
    fixtures = Dir[File.join(__dir__, "test/fixtures/*.xml")].sort
    output   = VALIDATOR_DIR.join("results").tap(&:mkpath)

    sh "java", "-jar", validator_jar.to_s, "-s", scenarios.to_s, "-r", scenarios_dir.to_s,
       "--output-directory", output.to_s, "--html", *fixtures
  end
end

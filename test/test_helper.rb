require "minitest/autorun"
require "base64"
require "builder"
require "date"
require "xrechnung"

# Minitest turns deprecation warnings on, and the builder gem emits one for nearly every document.
Warning[:deprecated] = false

FIXTURES = File.expand_path("fixtures", __dir__)

Dir[File.join(FIXTURES, "ruby", "*.rb")].sort.each { |file| require file }

module XmlHelpers
  def to_xml(entity, indent: 2, **options)
    xml = Builder::XmlMarkup.new(indent: indent)
    entity.to_xml(xml, **options)
    xml.target!
  end

  def assert_xml_fixture(fixture_base_name, entity)
    assert_equal File.read(File.join(FIXTURES, "scraps", "#{fixture_base_name}.xml")), to_xml(entity)
  end
end

Minitest::Spec.include XmlHelpers

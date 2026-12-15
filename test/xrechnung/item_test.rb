require "test_helper"

describe Xrechnung::Item do
  it "generates xml" do
    assert_xml_fixture "item", build_item
  end
end

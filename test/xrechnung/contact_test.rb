require "test_helper"

describe Xrechnung::Contact do
  it "generates xml" do
    assert_xml_fixture "contact", build_contact
  end
end

require "test_helper"

describe Xrechnung::Delivery do
  it "generates xml" do
    assert_xml_fixture "delivery", build_delivery
  end
end

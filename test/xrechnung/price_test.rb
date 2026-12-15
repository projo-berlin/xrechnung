require "test_helper"

describe Xrechnung::Price do
  it "generates xml" do
    assert_xml_fixture "price", build_price
  end
end

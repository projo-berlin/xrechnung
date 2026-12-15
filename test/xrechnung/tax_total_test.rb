require "test_helper"

describe Xrechnung::TaxTotal do
  it "generates xml" do
    assert_xml_fixture "tax_total", build_tax_total
  end
end

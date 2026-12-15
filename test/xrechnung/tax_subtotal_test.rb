require "test_helper"

describe Xrechnung::TaxSubtotal do
  it "generates xml" do
    assert_xml_fixture "tax_subtotal", build_tax_subtotal
  end
end

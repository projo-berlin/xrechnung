require "test_helper"

describe Xrechnung::TaxCategory do
  it "generates xml" do
    assert_xml_fixture "tax_category", build_tax_category
  end

  it "serializes no exemption reason for a standard-rated category" do
    assert_equal(
      "<cac:TaxCategory><cbc:ID>S</cbc:ID><cbc:Percent>19.00</cbc:Percent>" \
      "<cac:TaxScheme><cbc:ID>VAT</cbc:ID></cac:TaxScheme></cac:TaxCategory>",
      to_xml(Xrechnung::TaxCategory.new(id: "S", percent: 19), indent: 0)
    )
  end

  it "serializes the exemption reason code (BT-121) and text (BT-120) between Percent and TaxScheme" do
    category = Xrechnung::TaxCategory.new(
      id: "AE", percent: 0, tax_exemption_reason_code: "VATEX-EU-AE", tax_exemption_reason: "Reverse charge"
    )

    assert_equal(
      "<cac:TaxCategory><cbc:ID>AE</cbc:ID><cbc:Percent>0.00</cbc:Percent>" \
      "<cbc:TaxExemptionReasonCode>VATEX-EU-AE</cbc:TaxExemptionReasonCode>" \
      "<cbc:TaxExemptionReason>Reverse charge</cbc:TaxExemptionReason>" \
      "<cac:TaxScheme><cbc:ID>VAT</cbc:ID></cac:TaxScheme></cac:TaxCategory>",
      to_xml(category, indent: 0)
    )
  end
end

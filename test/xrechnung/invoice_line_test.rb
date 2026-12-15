require "test_helper"

describe Xrechnung::InvoiceLine do
  let(:line) do
    Xrechnung::InvoiceLine.new(
      id: 1,
      invoiced_quantity: Xrechnung::Quantity.new(160, "HUR"),
      line_extension_amount: 13_020,
      item: Xrechnung::Item.new(
        name: "Planung", commodity_classification: nil,
        classified_tax_category: Xrechnung::TaxCategory.new(id: "S", percent: 19, tax_scheme_id: "VAT")
      ),
      price: Xrechnung::Price.new(price_amount: 87.5, base_quantity: Xrechnung::Quantity.new(1, "HUR"))
    )
  end

  it "generates xml" do
    assert_xml_fixture "invoice_line", build_invoice_line
  end

  it "serializes no allowance or charge by default" do
    refute_includes to_xml(line, indent: 0), "AllowanceCharge"
  end

  it "serializes the line's allowances and charges (BG-27, BG-28) between LineExtensionAmount and Item" do
    line.allowance_charges = [Xrechnung::AllowanceCharge.new(charge_indicator: false, reason: "7,00 % Rabatt", amount: 980)]

    assert_includes(
      to_xml(line, indent: 0),
      '<cbc:LineExtensionAmount currencyID="EUR">13020.00</cbc:LineExtensionAmount>' \
      "<cac:AllowanceCharge><cbc:ChargeIndicator>false</cbc:ChargeIndicator>" \
      "<cbc:AllowanceChargeReason>7,00 % Rabatt</cbc:AllowanceChargeReason>" \
      '<cbc:Amount currencyID="EUR">980.00</cbc:Amount></cac:AllowanceCharge><cac:Item>'
    )
  end

  it "serializes a text line identifier (BT-126), such as a position number" do
    line.id = "1.2.3"

    assert_includes to_xml(line, indent: 0), "<cac:InvoiceLine><cbc:ID>1.2.3</cbc:ID>"
  end
end

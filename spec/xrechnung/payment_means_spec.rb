require "spec_helper"
require "builder"

RSpec.describe Xrechnung::PaymentMeans do
  def xml_of(payment_means)
    xml = Builder::XmlMarkup.new
    payment_means.to_xml(xml)
    xml.target!
  end

  it "serializes the direct debit mandate (BG-19) with its reference (BT-89) and debited account (BT-91)" do
    payment_means = described_class.new(
      payment_means_code: 59,
      payment_mandate: Xrechnung::PaymentMandate.new(id: "MANDATE-1", payer_financial_account_id: "DE89370400440532013000")
    )

    expect(xml_of(payment_means)).to eq(
      "<cbc:PaymentMeansCode>59</cbc:PaymentMeansCode>" \
      "<cac:PaymentMandate><cbc:ID>MANDATE-1</cbc:ID>" \
      "<cac:PayerFinancialAccount><cbc:ID>DE89370400440532013000</cbc:ID></cac:PayerFinancialAccount></cac:PaymentMandate>"
    )
  end

  it "serializes no mandate by default" do
    expect(xml_of(described_class.new(payment_means_code: 58))).not_to include("PaymentMandate")
  end
end

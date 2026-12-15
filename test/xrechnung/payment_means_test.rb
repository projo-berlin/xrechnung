require "test_helper"

describe Xrechnung::PaymentMeans do
  it "generates xml" do
    assert_xml_fixture "payment_means", build_payment_means
  end

  it "serializes the direct debit mandate (BG-19) with its reference (BT-89) and debited account (BT-91)" do
    payment_means = Xrechnung::PaymentMeans.new(
      payment_means_code: 59,
      payment_mandate: Xrechnung::PaymentMandate.new(id: "MANDATE-1", payer_financial_account_id: "DE89370400440532013000")
    )

    assert_equal(
      "<cbc:PaymentMeansCode>59</cbc:PaymentMeansCode>" \
      "<cac:PaymentMandate><cbc:ID>MANDATE-1</cbc:ID>" \
      "<cac:PayerFinancialAccount><cbc:ID>DE89370400440532013000</cbc:ID></cac:PayerFinancialAccount></cac:PaymentMandate>",
      to_xml(payment_means, indent: 0)
    )
  end

  it "serializes no mandate by default" do
    refute_includes to_xml(Xrechnung::PaymentMeans.new(payment_means_code: 58), indent: 0), "PaymentMandate"
  end
end

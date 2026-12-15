require "test_helper"

describe Xrechnung::PayeeFinancialAccount do
  it "generates xml" do
    assert_xml_fixture "payee_financial_account", build_payee_financial_account
  end
end

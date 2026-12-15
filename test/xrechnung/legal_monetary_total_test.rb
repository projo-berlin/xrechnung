require "test_helper"

describe Xrechnung::LegalMonetaryTotal do
  it "generates xml" do
    assert_xml_fixture "legal_monetary_total", build_legal_monetary_total
  end
end

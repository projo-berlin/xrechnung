require "test_helper"

describe Xrechnung::PartyTaxScheme do
  it "generates xml" do
    assert_xml_fixture "party_tax_scheme", build_party_tax_scheme
  end
end

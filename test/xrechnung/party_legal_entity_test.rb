require "test_helper"

describe Xrechnung::PartyLegalEntity do
  it "generates xml" do
    assert_xml_fixture "party_legal_entity", build_party_legal_entity
  end
end

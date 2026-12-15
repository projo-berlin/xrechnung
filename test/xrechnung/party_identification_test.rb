require "test_helper"

describe Xrechnung::PartyIdentification do
  it "serializes the scheme of the identifier, as the creditor identifier (BT-90) needs" do
    assert_equal(
      '<cac:PartyIdentification><cbc:ID schemeID="SEPA">DE98ZZZ09999999999</cbc:ID></cac:PartyIdentification>',
      to_xml(Xrechnung::PartyIdentification.new(id: "DE98ZZZ09999999999", scheme_id: "SEPA"), indent: 0)
    )
  end

  it "serializes no scheme by default" do
    assert_equal(
      "<cac:PartyIdentification><cbc:ID>42</cbc:ID></cac:PartyIdentification>",
      to_xml(Xrechnung::PartyIdentification.new(id: "42"), indent: 0)
    )
  end
end

require "spec_helper"
require "builder"

RSpec.describe Xrechnung::PartyIdentification do
  def xml_of(identification)
    xml = Builder::XmlMarkup.new
    identification.to_xml(xml)
    xml.target!
  end

  it "serializes the scheme of the identifier, as the creditor identifier (BT-90) needs" do
    expect(xml_of(described_class.new(id: "DE98ZZZ09999999999", scheme_id: "SEPA")))
      .to eq('<cac:PartyIdentification><cbc:ID schemeID="SEPA">DE98ZZZ09999999999</cbc:ID></cac:PartyIdentification>')
  end

  it "serializes no scheme by default" do
    expect(xml_of(described_class.new(id: "42"))).to eq("<cac:PartyIdentification><cbc:ID>42</cbc:ID></cac:PartyIdentification>")
  end
end

require "test_helper"

describe Xrechnung::Party do
  let(:party) do
    build_party
  end

  it "generates xml" do
    assert_xml_fixture "party", party
  end

  it "generates empty name tag" do
    party.name = ""

    assert_includes to_xml(party), "<cbc:Name/>"
  end

  it "generates flat party" do
    party.nested = false

    refute_includes to_xml(party), "<cac:Party>"
  end
end

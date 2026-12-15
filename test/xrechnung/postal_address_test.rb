require "test_helper"

describe Xrechnung::PostalAddress do
  it "generates xml" do
    assert_xml_fixture "postal_address", build_postal_address
  end

  describe "empty postal_address" do
    let(:postal_address) { Xrechnung::PostalAddress.new }

    it "generates empty xml" do
      assert_xml_fixture "postal_address_empty", postal_address
    end
  end
end

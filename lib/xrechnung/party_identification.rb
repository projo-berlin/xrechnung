module Xrechnung
  class PartyIdentification
    include MemberContainer

    # @!attribute id
    #   @return [String]
    member :id, type: String

    # The identification scheme, e.g. "SEPA" for the bank assigned creditor identifier BT-90
    #
    # @!attribute scheme_id
    #   @return [String]
    member :scheme_id, type: String, optional: true

    # noinspection RubyResolve
    def to_xml(xml)
      return "" if id.blank?

      xml.cac :PartyIdentification do
        xml.cbc :ID, id, **(scheme_id ? { schemeID: scheme_id } : {})
      end
    end
  end
end

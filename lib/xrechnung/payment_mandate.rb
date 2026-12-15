module Xrechnung
  # DIRECT DEBIT (BG-19)
  #
  # <cac:PaymentMandate>
  #   <cbc:ID>MANDATE-123</cbc:ID>
  #   <cac:PayerFinancialAccount>
  #     <cbc:ID>DE12500105170648489890</cbc:ID>
  #   </cac:PayerFinancialAccount>
  # </cac:PaymentMandate>
  class PaymentMandate
    include MemberContainer

    # Mandate reference identifier BT-89
    #
    # @!attribute id
    #   @return [String]
    member :id, type: String

    # Debited account identifier BT-91
    #
    # @!attribute payer_financial_account_id
    #   @return [String]
    member :payer_financial_account_id, type: String

    # noinspection RubyResolve
    def to_xml(xml)
      xml.cac :PaymentMandate do
        xml.cbc :ID, id
        xml.cac :PayerFinancialAccount do
          xml.cbc :ID, payer_financial_account_id
        end
      end
    end
  end
end

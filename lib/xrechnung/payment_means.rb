module Xrechnung
  # <cac:PaymentMeans>
  #   <cbc:PaymentMeansCode>30</cbc:PaymentMeansCode>
  #   <cac:PayeeFinancialAccount>
  #     <cbc:ID>DE12500105170648489890</cbc:ID>
  #     <cbc:Name>Harry Hirsch</cbc:Name>
  #     <cac:FinancialInstitutionBranch>
  #       <cbc:ID>XUFUXHB</cbc:ID>
  #     </cac:FinancialInstitutionBranch>
  #   </cac:PayeeFinancialAccount>
  # </cac:PaymentMeans>
  class PaymentMeans
    include MemberContainer

    # @!attribute payment_means_code
    #   @return [Integer]
    member :payment_means_code, type: Integer

    # @!attribute payment_means_name
    #  @return [String]
    member :payment_means_name, type: String, optional: true

    # @!attribute instruction_note
    #   @return [String]
    member :instruction_note, type: String, optional: true

    # @!attribute payment_id
    #   @return [String]
    member :payment_id, type: String, optional: true

    # @!attribute payee_financial_account
    #   @return [Xrechnung::PayeeFinancialAccount]
    member :payee_financial_account, type: Xrechnung::PayeeFinancialAccount

    # DIRECT DEBIT BG-19, required when payment_means_code is 59 (SEPA direct debit)
    #
    # @!attribute payment_mandate
    #   @return [Xrechnung::PaymentMandate]
    member :payment_mandate, type: Xrechnung::PaymentMandate, optional: true

    # noinspection RubyResolve
    # @param payment_due_date [Date] BT-9 of a credit note, which has no DueDate of its own
    def to_xml(xml, payment_due_date: nil)
      code_options = payment_means_name.present? ? { name: payment_means_name } : {}
      xml.cbc :PaymentMeansCode, payment_means_code, code_options
      xml.cbc :PaymentDueDate, payment_due_date if payment_due_date
      xml.cbc :InstructionNote, instruction_note if instruction_note
      xml.cbc :PaymentID, payment_id if payment_id
      payee_financial_account&.to_xml(xml)
      payment_mandate&.to_xml(xml)
    end
  end
end

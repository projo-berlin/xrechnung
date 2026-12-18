require "test_helper"

describe Xrechnung::Cii::Serializer do
  # A representative document mirroring what Invoicing::XrechnungenService#build_document
  # produces in the projo app: seller + buyer parties, one line, single VAT rate,
  # payment means, delivery, totals.
  let(:document) do
    doc = Xrechnung::Document.new
    doc.id = "RE-2026-0042"
    doc.issue_date = Date.new(2026, 6, 15)
    doc.due_date = Date.new(2026, 7, 15)
    doc.invoice_type_code = 380
    doc.buyer_reference = "04011000-12345-34"
    doc.notes = ["Vielen Dank fuer Ihren Auftrag."]
    doc.contract_document_reference_id = "V-2025-77"

    doc.accounting_supplier_party = Xrechnung::Party.new(
      endpoint: Xrechnung::Id.new("buero@example.de", "EM"),
      postal_address: Xrechnung::PostalAddress.new(
        street_name: "Architektenweg 1", city_name: "Berlin", postal_zone: "10115", country_id: "DE"
      ),
      party_identification: Xrechnung::PartyIdentification.new(id: "LIEF-1"),
      party_legal_entity: Xrechnung::PartyLegalEntity.new(registration_name: "Musterbüro GmbH", company_id: "HRB 12345"),
      contact: Xrechnung::Contact.new(name: "Anna Architekt", telephone: "+49 30 111111", electronic_mail: "anna@example.de"),
      party_tax_scheme: Xrechnung::PartyTaxScheme.new(tax_scheme_id: "VAT", company_id: "DE123456789")
    )

    doc.accounting_customer_party = Xrechnung::Party.new(
      postal_address: Xrechnung::PostalAddress.new(
        street_name: "Rathausstr. 5", city_name: "Berlin", postal_zone: "10178", country_id: "DE"
      ),
      party_legal_entity: Xrechnung::PartyLegalEntity.new(registration_name: "Bezirksamt Pankow"),
      party_tax_scheme: Xrechnung::PartyTaxScheme.new(tax_scheme_id: "VAT", company_id: "DE987654321")
    )

    doc.delivery = Xrechnung::Delivery.new(actual_delivery_date: Date.new(2026, 5, 31))

    doc.payment_means = Xrechnung::PaymentMeans.new(
      payment_means_code: 58, payment_id: "RE-2026-0042",
      payee_financial_account: Xrechnung::PayeeFinancialAccount.new(
        id: "DE12500105170648489890", name: "Musterbüro GmbH", financial_institution_branch_id: "INGDDEFFXXX"
      )
    )

    doc.tax_total = Xrechnung::TaxTotal.new(
      tax_amount: Xrechnung::Currency::EUR(190),
      tax_subtotals: [
        Xrechnung::TaxSubtotal.new(
          taxable_amount: Xrechnung::Currency::EUR(1000),
          tax_amount: Xrechnung::Currency::EUR(190),
          tax_category: Xrechnung::TaxCategory.new(id: "S", percent: 19, tax_scheme_id: "VAT")
        ),
      ]
    )

    doc.legal_monetary_total = Xrechnung::LegalMonetaryTotal.new(
      line_extension_amount: 1000, tax_exclusive_amount: 1000, tax_inclusive_amount: 1190, payable_amount: 1190
    )

    doc.invoice_lines = [
      Xrechnung::InvoiceLine.new(
        id: 1,
        invoiced_quantity: Xrechnung::Quantity.new(1, "C62"),
        line_extension_amount: 1000,
        item: Xrechnung::Item.new(
          description: "Architektenleistung Leistungsphase 5",
          name: "Planungsleistung",
          commodity_classification: nil,
          classified_tax_category: Xrechnung::TaxCategory.new(id: "S", percent: 19, tax_scheme_id: "VAT")
        ),
        price: Xrechnung::Price.new(price_amount: 1000, base_quantity: Xrechnung::Quantity.new(1, "C62"))
      ),
    ]

    doc
  end

  let(:xml) { Xrechnung::Cii::Serializer.new(document).to_xml }

  it "produces a complete, balanced XML document" do
    # Builder guarantees well-formedness by construction; full XML-schema /
    # Schematron validation is done downstream via the Mustang CLI. Here we just
    # assert the declaration and a balanced root element.
    assert xml.start_with?("<?xml"), "expected an XML declaration"
    assert_match(%r{<rsm:CrossIndustryInvoice\b.*</rsm:CrossIndustryInvoice>\s*\z}m, xml)
  end

  it "is a CrossIndustryInvoice with the ZUGFeRD namespaces" do
    assert_includes xml, "<rsm:CrossIndustryInvoice"
    assert_includes xml, 'xmlns:ram="urn:un:unece:uncefact:data:standard:ReusableAggregateBusinessInformationEntity:100"'
    assert_includes xml, 'xmlns:udt="urn:un:unece:uncefact:data:standard:UnqualifiedDataType:100"'
  end

  it "declares the EN16931 guideline profile" do
    assert_includes xml, "<ram:ID>#{Xrechnung::Cii::Serializer::GUIDELINE_ID}</ram:ID>"
  end

  it "declares the business process (BT-23) from the document profile_id" do
    assert_includes xml, "<ram:BusinessProcessSpecifiedDocumentContextParameter>"
    assert_includes xml, "<ram:ID>#{document.profile_id}</ram:ID>"
  end

  it "serializes the document header (BT-1, BT-3, BT-2)" do
    assert_includes xml, "<ram:ID>RE-2026-0042</ram:ID>"
    assert_includes xml, "<ram:TypeCode>380</ram:TypeCode>"
    assert_includes xml, '<udt:DateTimeString format="102">20260615</udt:DateTimeString>'
  end

  it "maps seller and buyer to TradeParty nodes" do
    assert_includes xml, "<ram:SellerTradeParty>"
    assert_includes xml, "<ram:Name>Musterbüro GmbH</ram:Name>"
    assert_includes xml, "<ram:BuyerTradeParty>"
    assert_includes xml, "<ram:Name>Bezirksamt Pankow</ram:Name>"
  end

  it "maps VAT and totals into the settlement group" do
    assert_includes xml, "<ram:RateApplicablePercent>19.00</ram:RateApplicablePercent>"
    assert_includes xml, '<ram:TaxTotalAmount currencyID="EUR">190.00</ram:TaxTotalAmount>'
    assert_includes xml, "<ram:GrandTotalAmount>1190.00</ram:GrandTotalAmount>"
    assert_includes xml, "<ram:DuePayableAmount>1190.00</ram:DuePayableAmount>"
  end

  it "omits the exemption reason (BT-120, BT-121) for a standard-rated category" do
    refute_includes xml, "ExemptionReason"
  end

  describe "with a reverse-charge VAT breakdown (category AE)" do
    before do
      document.tax_total.tax_subtotals.first.tax_category = Xrechnung::TaxCategory.new(
        id: "AE", percent: 0, tax_exemption_reason_code: "VATEX-EU-AE", tax_exemption_reason: "Reverse charge"
      )
    end

    it "serializes the reason and its code where the CII sequence expects them, as BR-AE-10 demands one" do
      assert_match(
        %r{<ram:TypeCode>VAT</ram:TypeCode>\s*<ram:ExemptionReason>Reverse charge</ram:ExemptionReason>\s*<ram:BasisAmount>},
        xml
      )
      assert_match(
        %r{<ram:CategoryCode>AE</ram:CategoryCode>\s*<ram:ExemptionReasonCode>VATEX-EU-AE</ram:ExemptionReasonCode>\s*<ram:RateApplicablePercent>0.00<},
        xml
      )
    end
  end

  it "states the base quantity of a line's price (BT-149, BT-150)" do
    document.invoice_lines.first.price.base_quantity = Xrechnung::Quantity.new(100, "P1")

    assert_includes xml, '<ram:BasisQuantity unitCode="P1">100.00</ram:BasisQuantity>'
  end

  it "serializes a line's allowances and charges (BG-27, BG-28) between its tax and its monetary summation" do
    document.invoice_lines.first.allowance_charges = [
      Xrechnung::AllowanceCharge.new(charge_indicator: true, reason: "10,00 % Umbauzuschlag", amount: 100),
    ]

    assert_includes(
      xml.gsub(/>\s+</, "><"),
      "</ram:ApplicableTradeTax><ram:SpecifiedTradeAllowanceCharge>" \
      "<ram:ChargeIndicator><udt:Indicator>true</udt:Indicator></ram:ChargeIndicator>" \
      "<ram:ActualAmount>100.00</ram:ActualAmount><ram:Reason>10,00 % Umbauzuschlag</ram:Reason>" \
      "</ram:SpecifiedTradeAllowanceCharge><ram:SpecifiedTradeSettlementLineMonetarySummation>"
    )
  end

  it "omits InvoiceReferencedDocument when the document has no billing reference" do
    refute_includes xml, "<ram:InvoiceReferencedDocument>"
  end

  describe "with a billing reference (BG-3)" do
    before do
      document.invoice_type_code = 381
      document.billing_references = [Xrechnung::InvoiceDocumentReference.new(id: "RE-2026-0041", issue_date: Date.new(2026, 5, 20))]
    end

    it "serializes the preceding invoice after the monetary summation" do
      assert_match(
        %r{</ram:SpecifiedTradeSettlementHeaderMonetarySummation>\s*<ram:InvoiceReferencedDocument>\s*<ram:IssuerAssignedID>RE-2026-0041</ram:IssuerAssignedID>\s*<ram:FormattedIssueDateTime>\s*<qdt:DateTimeString format="102">20260520</qdt:DateTimeString>},
        xml
      )
    end
  end

  it "states only the first preceding invoice, as CII allows one InvoiceReferencedDocument" do
    document.billing_references = [
      Xrechnung::InvoiceDocumentReference.new(id: "AR-001", issue_date: Date.new(2026, 3, 31)),
      Xrechnung::InvoiceDocumentReference.new(id: "AR-002", issue_date: Date.new(2026, 4, 30)),
    ]

    assert_equal 1, xml.scan("<ram:InvoiceReferencedDocument>").size
    assert_includes xml, "<ram:IssuerAssignedID>AR-001</ram:IssuerAssignedID>"
  end

  describe "with a document allowance (BG-20)" do
    before do
      document.allowance_charges = [
        Xrechnung::AllowanceCharge.new(
          charge_indicator: false, reason: "Sicherheitseinbehalt", amount: 100,
          tax_category: Xrechnung::TaxCategory.new(id: "S", percent: 19),
        ),
      ]
      document.legal_monetary_total = Xrechnung::LegalMonetaryTotal.new(
        line_extension_amount: 1000, allowance_total_amount: 100, tax_exclusive_amount: 900,
        tax_inclusive_amount: 1071, payable_amount: 1071
      )
    end

    it "serializes it with its VAT category between the VAT breakdown and the payment terms" do
      assert_includes(
        xml.gsub(/>\s+</, "><"),
        "</ram:ApplicableTradeTax><ram:SpecifiedTradeAllowanceCharge>" \
        "<ram:ChargeIndicator><udt:Indicator>false</udt:Indicator></ram:ChargeIndicator>" \
        "<ram:ActualAmount>100.00</ram:ActualAmount><ram:Reason>Sicherheitseinbehalt</ram:Reason>" \
        "<ram:CategoryTradeTax><ram:TypeCode>VAT</ram:TypeCode><ram:CategoryCode>S</ram:CategoryCode>" \
        "<ram:RateApplicablePercent>19.00</ram:RateApplicablePercent></ram:CategoryTradeTax>" \
        "</ram:SpecifiedTradeAllowanceCharge><ram:SpecifiedTradePaymentTerms>"
      )
    end

    it "states the allowance total (BT-107) between the line total and the tax basis" do
      assert_match(
        %r{<ram:LineTotalAmount>1000\.00</ram:LineTotalAmount>\s*<ram:AllowanceTotalAmount>100\.00</ram:AllowanceTotalAmount>\s*<ram:TaxBasisTotalAmount>900\.00</ram:TaxBasisTotalAmount>},
        xml
      )
    end
  end

  it "omits TotalPrepaidAmount when the document has no prepaid amount" do
    refute_includes xml, "<ram:TotalPrepaidAmount>"
  end

  describe "with a prepaid amount (BT-113)" do
    before do
      document.legal_monetary_total = Xrechnung::LegalMonetaryTotal.new(
        line_extension_amount: 1000, tax_exclusive_amount: 1000, tax_inclusive_amount: 1190,
        prepaid_amount: 59.5, payable_amount: 1130.5
      )
    end

    it "serializes it between GrandTotalAmount and DuePayableAmount" do
      assert_match(
        %r{<ram:GrandTotalAmount>1190\.00</ram:GrandTotalAmount>\s*<ram:TotalPrepaidAmount>59\.50</ram:TotalPrepaidAmount>\s*<ram:DuePayableAmount>1130\.50</ram:DuePayableAmount>},
        xml
      )
    end
  end

  describe "with a rounding amount (BT-114)" do
    before do
      document.legal_monetary_total = Xrechnung::LegalMonetaryTotal.new(
        line_extension_amount: 1000, tax_exclusive_amount: 1000, tax_inclusive_amount: 1190.01,
        payable_rounding_amount: -0.01, payable_amount: 1190
      )
    end

    it "serializes it immediately before GrandTotalAmount" do
      assert_match(
        %r{</ram:TaxTotalAmount>\s*<ram:RoundingAmount>-0\.01</ram:RoundingAmount>\s*<ram:GrandTotalAmount>1190\.01</ram:GrandTotalAmount>},
        xml
      )
    end
  end

  it "maps the IBAN/BIC payment means" do
    assert_includes xml, "<ram:IBANID>DE12500105170648489890</ram:IBANID>"
    assert_includes xml, "<ram:BICID>INGDDEFFXXX</ram:BICID>"
  end

  describe "with supporting documents (BG-24)" do
    let(:xml) do
      Xrechnung::Cii::Serializer.new(
        document,
        attachments: [{ filename: "anhang-1.pdf", name: "Leistungsnachweis", mime: "application/pdf", content: "%PDF-1.4 stub" }]
      ).to_xml
    end

    it "declares each attachment as an AdditionalReferencedDocument with its base64 binary" do
      assert_includes xml, "<ram:AdditionalReferencedDocument>"
      assert_includes xml, "<ram:IssuerAssignedID>anhang-1.pdf</ram:IssuerAssignedID>"
      assert_includes xml, "<ram:TypeCode>916</ram:TypeCode>"
      assert_includes xml, "<ram:Name>Leistungsnachweis</ram:Name>"
      assert_includes xml, %(<ram:AttachmentBinaryObject mimeCode="application/pdf" filename="anhang-1.pdf">)
      assert_includes xml, Base64.strict_encode64("%PDF-1.4 stub")
    end
  end
end

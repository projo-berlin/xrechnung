def build_party
  Xrechnung::Party.new(
    postal_address:     build_postal_address,
    party_tax_scheme:   build_party_tax_scheme,
    party_legal_entity: build_party_legal_entity,
    contact:            build_contact,
  )
end

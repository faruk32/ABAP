@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection View OF ZHIMS_I_DOC_FEES_ITEM'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@Search.searchable: true
define view entity ZHIMS_C_DOC_FEES_ITEM
  as projection on ZHIMS_I_DOC_FEES_ITEM
{
  key uuid,
  key slno,
      accodate,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      doctorname,
      doctorid,
      doctordept,
      payername,
      payercat,
      payerid,
      patientid,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      patientname,
      billno,
      admid,
      admdate,
      disdate,
      @Semantics.currencyCode: true
      cukyfield,
      billcharge,
      @Semantics.unitOfMeasure: true
      unit_field,
      docqty,
      servicetype,
      opdprocedure,
      ipdprocedure,
      roleplay,
      roleplayqty,
      roleplayamt,
      referral,
      grossamt,
      tds,
      netamt,
      packageamt,
      device,
      implant,
      implantballon,
      zcreatedby,
      zcreatedat,
      zchangedby,
      zlcllastchanged,
      zlastchanged,
      /* Associations */
      _hdr : redirected to parent ZHIMS_C_DOC_FEES_HD
}

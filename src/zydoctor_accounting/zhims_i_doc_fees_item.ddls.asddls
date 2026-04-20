@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic View for ZDOC_FEES_ITEM'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZHIMS_I_DOC_FEES_ITEM
  as select from zdoc_fees_item
  association to parent ZHIMS_I_DOC_FEES_HD as _hdr on $projection.uuid = _hdr.uuid
{
  key uuid,
  key slno,
      accodate,
      doctorname,
      doctorid,
      doctordept,
      payername,
      payercat,
      payerid,
      patientid,
      patientname,
      billno,
      admid,
      admdate,
      disdate,
      @Consumption.valueHelpDefinition: [ {
       entity.name: 'I_CurrencyStdVH',
       entity.element: 'Currency',
       useForValidation: true
       } ]
      cukyfield,
      @Semantics.amount.currencyCode: 'cukyfield'
      billcharge,

      unit_field,
      @Semantics.quantity.unitOfMeasure: 'unit_field'
      docqty,
      servicetype,
      opdprocedure,
      ipdprocedure,
      roleplay,
      @Semantics.quantity.unitOfMeasure: 'unit_field'
      roleplayqty,
      @Semantics.amount.currencyCode: 'cukyfield'
      roleplayamt,
      @Semantics.amount.currencyCode: 'cukyfield'
      referral,
      @Semantics.amount.currencyCode: 'cukyfield'
      grossamt,
      @Semantics.amount.currencyCode: 'cukyfield'
      tds,
      @Semantics.amount.currencyCode: 'cukyfield'
      netamt,
      @Semantics.amount.currencyCode: 'cukyfield'
      packageamt,
      @Semantics.amount.currencyCode: 'cukyfield'
      device,
      @Semantics.amount.currencyCode: 'cukyfield'
      implant,
      @Semantics.amount.currencyCode: 'cukyfield'
      implantballon,
      zcreatedby,
      zcreatedat,
      zchangedby,
      zlcllastchanged,
      zlastchanged,
      _hdr
}

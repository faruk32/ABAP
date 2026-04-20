@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'MIS For total amount for doctor'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define view entity ZMIS_TOTAL_AMOUNT
  as select from ZHIMS_I_DOC_FEES_HD
  association [*] to ZSUM_AMOUNT_DOCTOR as _sumamt on $projection.uuid = _sumamt.uuid
{
  key   uuid,
  key   _sumamt.doctorid,
  key   _sumamt.doctorname,
        fromdate,
        todate,
        _sumamt.cukyfield,
        @Semantics.amount.currencyCode: 'cukyfield'
        _sumamt.Totalbillcharge,
        @Semantics.amount.currencyCode: 'cukyfield'
        _sumamt.TotalGross,
        @Semantics.amount.currencyCode: 'cukyfield'
        _sumamt.TotalTds,
        @Semantics.amount.currencyCode: 'cukyfield'
        _sumamt.TotalNet,

        /* Associations */
        _feesitem,
        _sumamt
}

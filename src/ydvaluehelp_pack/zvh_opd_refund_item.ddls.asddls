@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Value help for create refund item'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity zvh_opd_refund_item as select from ZHIM_I_SERVICES
left outer join zhims_i_clinicz_book on zhims_i_clinicz_book.opd_id = ZHIM_I_SERVICES.opd_id
                                      and zhims_i_clinicz_book.payer = ZHIM_I_SERVICES.payer
{
    key zhims_i_clinicz_book.opd_id,

    key zhims_i_clinicz_book.payer,
    zhims_i_clinicz_book.patient_id,
    ZHIM_I_SERVICES.ser_pack,
    ZHIM_I_SERVICES.sermatnr,
    ZHIM_I_SERVICES.sermtart,
    zhims_i_clinicz_book.docname,
    ZHIM_I_SERVICES.cuky_field,
    @Semantics.quantity.unitOfMeasure: 'quan'
    ZHIM_I_SERVICES.quanty,
     ZHIM_I_SERVICES.quan,
    
    @Semantics.amount.currencyCode: 'cuky_field'
    ZHIM_I_SERVICES.amount,
     @Semantics.amount.currencyCode: 'cuky_field'
    zhims_i_clinicz_book.charge

}

@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'IPD Doctor Visit'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity ZHIMS_I_IPD_DOC_VISIT
  as select from zipd_doctor
  as doctor                                                                                        
//  **************************************                                                      
//  location wise fiteration added on 19.09.2025                                                
//  **************************************                                                      
  inner join   ZHIMS_I_PATIENT_REG as pat_reg on pat_reg.customerid = doctor.patient_id            
  inner join   ZC_Userlocation     as uloc    on uloc.user_cb           = $session.user         
                                              and(                                              
                                                (                                               
                                                  uloc.Location         = pat_reg.zloc_detl     
                                                )                                               
                                                or(                                             
                                                  uloc.Location         = ''                    
                                                  and pat_reg.zloc_detl = 'KOLKATA'             
                                                  or pat_reg.zloc_detl  = 'SILIGURI'            
                                                )                                               
                                              )       
  composition [1..*] of ZHIMS_I_IPD_DOC_VISIT_ITM as _item
{
  key doctor.adm_id,
  key doctor.patient_id,
  key doctor.vdate,
      doctor.sydate,
      doctor.fullname,
      doctor.payer,
      doctor.payeruhid,
      doctor.cuky_field,
      @Semantics.amount.currencyCode: 'cuky_field'
      doctor.netamount,
      @Semantics.amount.currencyCode: 'cuky_field'
      doctor.cancelamt,
      doctor.prepd,
      @Semantics.user.createdBy: true
      doctor.zcreatedby      as Zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      doctor.zcreatedat      as Zcreatedat,
      @Semantics.user.lastChangedBy: true
      doctor.zchngdby        as Zchngdby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      doctor.zlcllastchanged as Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      doctor.zlastchanged    as Zlastchanged,
      _item
}

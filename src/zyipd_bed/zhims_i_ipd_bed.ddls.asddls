@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic View for IPD Bed'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define root view entity ZHIMS_I_IPD_BED
  as select from zipd_bed
  as bed                                                                                          
//  **************************************                                                      
//  location wise fiteration added on 19.09.2025                                                
//  **************************************                                                      
  inner join   ZHIMS_I_PATIENT_REG as pat_reg on pat_reg.customerid = bed.patient_id            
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
  composition [*] of ZHIMS_I_IPD_BED_ITEM as _child
{

  key bed.patient_id      as PatientId,
  key bed.adm_id          as AdmId,
      bed.bed_id          as BedId,
      bed.bed_type        as BedType,
      bed.rate_typ        as Ratetyp,
      bed.availability    as Availability,
      //
      //      chgbl_bed_typ   as ChgblBedTyp,
      //      bdate           as Bdate,
      //      btime           as Btime,
      bed.eff_date        as EffDate,
      bed.eff_time        as EffTime,
      bed.cuky_field      as CukyField,
      @Semantics.amount.currencyCode: 'CukyField'
      bed.bednetamount    as Bednetamount,
      @Semantics.user.createdBy: true
      bed.zcreatedby      as Zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      bed.zcreatedat      as Zcreatedat,
      @Semantics.user.lastChangedBy: true
      bed.zchngdby        as Zchngdby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      bed.zlcllastchanged as Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      bed.zlastchanged    as Zlastchanged,
      _child

}

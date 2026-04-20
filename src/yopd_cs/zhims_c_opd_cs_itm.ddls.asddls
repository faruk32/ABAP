@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'ZOPD_CS Consumption View'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define view entity ZHIMS_C_OPD_CS_ITM
//provider contract transactional_query
 as projection on ZHIMS_I_OPD_CS_ITM
 {
 key Zdoctorid,
 key Zslno, 
 Zday,
 Ztimefromhour,
 Ztimefrommin,
 Ztimetohour,
 Ztimetomin,
 Zscheduleweek,
 Zmaxallowbooking,
 zlastchanged,
 zlcllastchanged,
 /* Associations */
 _parent : redirected to parent ZHIMS_C_OPD_CS
 }

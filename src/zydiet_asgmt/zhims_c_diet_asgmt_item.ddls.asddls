@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection View for Diet Assignment Item'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@Search.searchable: true
define view entity zhims_c_diet_asgmt_item as projection on ZHIMS_I_DIET_ASGMT_item
{   
    @Search.defaultSearchElement: true
    key patient_id,
    key ipd_id,
    key asgmt_id,
    diet_asgd,
    bkf,
    lunch,
    dinner,
    validf,
    validt,
    
    /* Associations */
    @Search.defaultSearchElement: true
    _hdr: redirected to parent ZHIMS_C_DIET_ASGMT_HDR
}

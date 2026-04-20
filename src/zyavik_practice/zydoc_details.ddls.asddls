@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'ZYDOC_I_DETAILS'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZYDOC_DETAILS as select from zydoc_detail

{
    key id as Id,
    name as Name,
    department as Department,
    zcreatedby as Zcreatedby,
    zcreatedat as Zcreatedat,
    zchangedby as Zchangedby,
    zlcllastchanged as Zlcllastchanged,
    zlastchanged as Zlastchanged
    
}

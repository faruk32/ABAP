@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic view of ZPBILL_INDENT'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZHIMS_I_ZPBILL_INDENT as select from zpbill_indent
composition [*] of ZHIMS_I_ZPBILL_INDENT_I as _child

{
    key patientid as Patientid,
    key provbill as Provbill,
    indentno as Indentno,
    zdate as Zdate,
    effecdate as Effecdate,
    effectime as Effectime,
    patname as Patname,
    custsta as Custsta,
    bedno as Bedno,
    refedoc as Refedoc,
    hospdoc as Hospdoc,
    billsettle as Billsettle,
    basedon as Basedon,
    cuky_field as CukyField,
@Semantics.amount.currencyCode: 'CukyField'
    zgrossamt as Zgrossamt,
@Semantics.amount.currencyCode: 'CukyField'
    
    discamt as Discamt,
@Semantics.amount.currencyCode: 'CukyField'
    
    netamt as Netamt,
    zlcllastchanged as Zlcllastchanged,
    zlastchanged as Zlastchanged,
      _child
}

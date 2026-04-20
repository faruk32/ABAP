@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Molecule name and shot key'
@Metadata.ignorePropagatedAnnotations: true
@Search.searchable: true
define root view entity ZI_Molecule_group
  as select from zphar_mole_group as _molecule
    inner join   ZC_Userlocation  as uloc on uloc.user_cb             = $session.user
                                          and(
                                            (
                                              uloc.Location           = _molecule.location
                                            )
                                            or(
                                              uloc.Location           = ''
                                              and(
                                                _molecule.location    = 'KOLKATA'
                                                or _molecule.location = 'SILIGURI'
                                              )
                                            )
                                          )
  composition [*] of ZI_MOLECULE_GROUP_ITEM as _child


{
  key  _molecule.matnr                            as Matnr,
  key  _molecule.sfmolecule                       as Sfmolecule,
       @EndUserText.label: 'Location'
  key  _molecule.location                         as Location,
       cast( case when _molecule.location = 'KOLKATA'
                              then  'KL01'
                              when _molecule.location = 'SILIGURI'
                              then 'SL01'
                            else   ''
                      end  as  abap.char( 120 ) ) as plant,
       //      @Search.defaultSearchElement: true
       //      @Search.fuzzinessThreshold: 0.7
       //      @Search.ranking: #HIGH
       _molecule.maktx                            as Maktx,
       @Search.defaultSearchElement: true
       @Search.fuzzinessThreshold: 0.7
       @Search.ranking: #HIGH
       _molecule.moleculename                     as Moleculename,
       @Search.defaultSearchElement: true
       @Search.fuzzinessThreshold: 0.7
       @Search.ranking: #HIGH
       _molecule.moleculedes                      as Moleculedes,
       @EndUserText.label: 'Formulation'
       _molecule.productstatus                    as Productstatus,
       @EndUserText.label: 'Drug Type'
       _molecule.drugtype                         as DrugType,
       @EndUserText.label: 'Lead Time'
       _molecule.leadtime                         as LeadTime,
       @EndUserText.label: 'Ordering Cost'
       _molecule.orderingcost                     as OrderingCost,
       @Semantics.user.createdBy: true
       _molecule.zcreatedby                       as ZcreatedBy,
       @Semantics.systemDateTime.createdAt: true
       _molecule.zcreatedat                       as ZcreatedAt,
       @Semantics.user.lastChangedBy: true
       _molecule.zchngdby                         as ZchangedBy,
       //      @Semantics.user.lastChangedBy: true
       //      zchngdat        as ZchngdAt,
       @Semantics.systemDateTime.localInstanceLastChangedAt: true
       _molecule.zlcllastchanged                  as Zlcllastchanged,
       @Semantics.systemDateTime.lastChangedAt: true
       _molecule.zlastchanged                     as Zlastchanged,
       _child
       //    _association_name // Make association public
}

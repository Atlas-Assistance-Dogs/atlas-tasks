@IsTest
private class PrimaryCertificationTest {
  @IsTest
  static void calculatesPrimaryCertificationInPriorityOrder() {
    List<Contact> contacts = new List<Contact>{
      new Contact(
        LastName = 'PrimaryCertFacilitator',
        atlas1__Positions__c = 'Team Facilitator',
        atlas1__FacilitatorStatus__c = 'Certified-Active'
      ),
      new Contact(
        LastName = 'PrimaryCertTrainer',
        atlas1__Positions__c = 'Trainer',
        atlas1__TrainerStatus__c = 'Certified-Active'
      ),
      new Contact(
        LastName = 'PrimaryCertClient',
        atlas1__Positions__c = 'Client',
        atlas1__ClientStatus__c = 'Certified-Active'
      ),
      new Contact(
        LastName = 'PrimaryCertFacilitatorPriority',
        atlas1__Positions__c = 'Team Facilitator;Trainer;Client',
        atlas1__FacilitatorStatus__c = 'Certified-Active',
        atlas1__TrainerStatus__c = 'Certified-Active',
        atlas1__ClientStatus__c = 'Certified-Active'
      ),
      new Contact(
        LastName = 'PrimaryCertTrainerFallback',
        atlas1__Positions__c = 'Team Facilitator;Trainer',
        atlas1__FacilitatorStatus__c = 'Inactive',
        atlas1__TrainerStatus__c = 'Certified-Active'
      ),
      new Contact(
        LastName = 'PrimaryCertClientFallback',
        atlas1__Positions__c = 'Trainer;Client',
        atlas1__TrainerStatus__c = 'Inactive',
        atlas1__ClientStatus__c = 'Certified-Active'
      ),
      new Contact(
        LastName = 'PrimaryCertNone',
        atlas1__Positions__c = 'Team Facilitator;Trainer;Client',
        atlas1__FacilitatorStatus__c = 'In Training',
        atlas1__TrainerStatus__c = 'In Training',
        atlas1__ClientStatus__c = 'In Training'
      )
    };
    insert contacts;

    Set<Id> contactIds = new Set<Id>();
    for (Contact contact : contacts) {
      contactIds.add(contact.Id);
    }

    Map<String, String> certificationByLastName = new Map<String, String>();
    for (Contact contact : [
      SELECT LastName, PrimaryCertification__c
      FROM Contact
      WHERE Id IN :contactIds
    ]) {
      certificationByLastName.put(
        contact.LastName,
        contact.PrimaryCertification__c
      );
    }

    System.assertEquals(
      'Team Facilitator',
      certificationByLastName.get('PrimaryCertFacilitator')
    );
    System.assertEquals(
      'Trainer',
      certificationByLastName.get('PrimaryCertTrainer')
    );
    System.assertEquals(
      'Client',
      certificationByLastName.get('PrimaryCertClient')
    );
    System.assertEquals(
      'Team Facilitator',
      certificationByLastName.get('PrimaryCertFacilitatorPriority')
    );
    System.assertEquals(
      'Trainer',
      certificationByLastName.get('PrimaryCertTrainerFallback')
    );
    System.assertEquals(
      'Client',
      certificationByLastName.get('PrimaryCertClientFallback')
    );
    System.assert(
      String.isBlank(certificationByLastName.get('PrimaryCertNone')),
      'Expected no primary certification when no role is certified-active'
    );
  }
}

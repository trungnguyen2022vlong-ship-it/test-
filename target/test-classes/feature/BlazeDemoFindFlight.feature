Feature: BlazeDemo Flight Booking
  Background: open web page
    Given I open web page the BlazeDemo

  @smokeTest @blazedemo
  Scenario Outline: Search available flights successfully
    When I search flights from "<from>" to "<to>"
    Then I verify the reserve page is displayed from "<from>" to "<to>"
    And The flight list table should be visible

    Examples:
      | from         | to     |
      | Boston       | London |
      | Philadelphia | Rome   |

  @smokeTest @blazedemo
  Scenario Outline: Navigate to purchase page successfully
    When I search flights from "<from>" to "<to>"
    And I choose flight number <flight_index>
    Then I verify the purchase page is displayed
    And The purchase form should be visible

    Examples:
      | from   | to     | flight_index |
      | Boston | London | 1            |

  @smokeTest @blazedemo @purchase @valid
  Scenario Outline: Purchase a flight successfully
    When I search flights from "<from>" to "<to>"
    And I choose flight number <flight_index>
    And I fill purchase information: name "<name>", address "<address>", city "<city>", state "<state>", zip code "<zip_code>", card number "<card_number>", card month "<card_month>", card year "<card_year>", name on card "<name_on_card>"
    And I click on the Purchase Flight button
    Then I verify the confirmation page is displayed
    And The confirmation table should contain booking details

    Examples:
      | from   | to     | flight_index | name          | address  | city        | state       | zip_code | card_number      | card_month | card_year | name_on_card               |
      | Boston | London | 1            | Phuong Nguyen | Binh Phu | Ho Chi Minh | Ho Chi Minh | 700000   | 4378410012345678 | 12         | 2026      | NGUYEN HUU HOAI PHUONG     |

  @smokeTest @blazedemo @purchase @data
  Scenario: Purchase a flight with data from properties
    When I search flights using configured route
    And I choose flight number 1
    And I fill purchase information using configured data
    And I click on the Purchase Flight button
    Then I verify the confirmation page is displayed
    And The confirmation table should contain booking details



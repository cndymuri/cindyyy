// SPDX-License-Identifier: GPL-3.0

pragma solidity >=0.8.2 <0.9.0;

contract RideSharing {
    enum Status { Requested, Accepted, Funded, CompletedByDriver, Finalized, Cancelled }

    struct Driver {
        string name;
        string plateNumber;
        uint256 rate;
        bool isRegistered;
    }

    struct Ride {
        address passenger;
        address driver;
        uint256 amount;
        Status status;
        string pickup;
        string destination;
    }

    mapping(address => Driver) public drivers;
    Ride[] public rides;

    // A. Data Pengemudi [cite: 55, 56]
    function registerDriver(string memory _name, string memory _plate, uint256 _rate) public {
        require(!drivers[msg.sender].isRegistered, "Driver already registered"); 
        drivers[msg.sender] = Driver(_name, _plate, _rate, true); 
    }

    // B. Pemesanan Perjalanan [cite: 58, 59, 66]
    function requestRide(string memory _pickup, string memory _destination, uint256 _amount) public {
        rides.push(Ride({
            passenger: msg.sender,
            driver: address(0),
            amount: _amount,
            status: Status.Requested,
            pickup: _pickup,
            destination: _destination
        }));
    }

    function acceptRide(uint256 _rideId) public {
        require(drivers[msg.sender].isRegistered, "Must be a driver");
        require(rides[_rideId].status == Status.Requested, "Ride not available");
        rides[_rideId].driver = msg.sender;
        rides[_rideId].status = Status.Accepted; 
    }

    function fundRide(uint256 _rideId) public payable {
        require(msg.sender == rides[_rideId].passenger, "Only passenger can fund");
        require(msg.value == rides[_rideId].amount, "Incorrect payment amount");
        rides[_rideId].status = Status.Funded; 
    }

    function completeRide(uint256 _rideId) public {
        require(msg.sender == rides[_rideId].driver, "Only driver can complete");
        rides[_rideId].status = Status.CompletedByDriver; 
    }

    function confirmArrival(uint256 _rideId) public {
        Ride storage ride = rides[_rideId];
        require(msg.sender == ride.passenger, "Only passenger can confirm");
        require(ride.status == Status.CompletedByDriver, "Ride not completed by driver");
        
        ride.status = Status.Finalized; 
(       bool success, ) = payable(ride.driver).call{value: ride.amount}("");
    require(success, "Transfer to driver failed");    }
}
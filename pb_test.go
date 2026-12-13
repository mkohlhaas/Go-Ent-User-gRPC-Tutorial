package main

import (
	"testing"

	"user-grpc/ent/proto/entpb"
)

func TestUserProto(t *testing.T) {
	user := entpb.User{
		Name:         "michael",
		EmailAddress: "michael@example.com",
	}
	if user.GetName() != "michael" {
		t.Fatal("expected user name to be michael")
	}
	if user.GetEmailAddress() != "michael@example.com" {
		t.Fatal("expected email address to be michael@example.com")
	}
}

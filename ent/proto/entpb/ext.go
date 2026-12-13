package entpb

import (
	"context"

	"user-grpc/ent"
	"user-grpc/ent/user"

	"google.golang.org/protobuf/types/known/emptypb"
)

// ExtService implements ExtServiceServer.
type ExtService struct {
	client *ent.Client
	UnimplementedExtServiceServer
}

// NewExtService returns a new ExtService.
func NewExtService(client *ent.Client) *ExtService {
	return &ExtService{
		client: client,
	}
}

// TopUser returns the user with the highest ID.
func (s *ExtService) TopUser(ctx context.Context, _ *emptypb.Empty) (*User, error) {
	u, err := s.client.User.Query().Order(ent.Desc(user.FieldID)).First(ctx)
	if err != nil {
		return nil, err
	}
	return toProtoUser(u)
}

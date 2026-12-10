#include "pch.h"
#include "RotatorComponent.h"
#include "Framework/Actor.h"
#include "Core/Factory.h"

namespace nu
{
	FACTORY_REGISTER(RotatorComponent)

	void RotatorComponent::Update(float dt)
	{
		auto transform = m_owner->GetTransform();
		transform.rotation *= glm::quat(glm::radians(m_rotation * dt));
		m_owner->SetTransform(transform);
	}

	void RotatorComponent::Read(const json::value_t& value)
	{
		Component::Read(value);

		JSON_READ_NAME(value, "rotation", m_rotation);
	}

	void RotatorComponent::UpdateGui()
	{
		ImGui::DragFloat3("Rotation", glm::value_ptr(m_rotation), 0.1f);
	}
}
